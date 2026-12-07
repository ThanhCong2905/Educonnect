(() => {
  'use strict';
  const modalElement = document.getElementById('workspace-modal');
  const content = document.getElementById('workspace-content');
  const modal = modalElement ? bootstrap.Modal.getOrCreateInstance(modalElement) : null;
  let trigger, request, saving = false;
  const baselines=new WeakMap(),discardAllowed=new WeakSet(),completedForms=new WeakSet();
  function fingerprint(form,emptyChat=false){return JSON.stringify([...new FormData(form)].filter(([name,value])=>!['__RequestVerificationToken','RowVersion','MaThaoTac','ConcurrencyStamp'].includes(name)&&!(emptyChat&&name==='Files')&&(typeof value==='string'||value.name)).map(([name,value])=>[name,emptyChat&&name==='NoiDung'?'':typeof value==='string'?value:[value.name,value.size,value.lastModified]]));}
  function rememberForms(root){root.querySelectorAll('form[method="post"],form[method="POST"]').forEach(form=>{if(!baselines.has(form))baselines.set(form,fingerprint(form));});}
  function confirmDiscard(element,event){
    if(discardAllowed.delete(element))return;
    const changed=[...element.querySelectorAll('form')].find(form=>!completedForms.has(form)&&baselines.has(form)&&fingerprint(form)!==baselines.get(form));
    if(!changed)return;
    event.preventDefault();
    const existing=element.querySelector('[data-discard-warning]');if(existing){existing.querySelector('button')?.focus();return;}
    const previous=document.activeElement,warning=document.createElement('div');warning.className='discard-warning';warning.dataset.discardWarning='';warning.setAttribute('role','alert');
    const title=document.createElement('strong');title.textContent='Đóng biểu mẫu?';
    const text=document.createElement('p');text.textContent='Những thay đổi chưa lưu sẽ bị mất.';
    const actions=document.createElement('div');actions.className='actions';
    const keep=document.createElement('button');keep.type='button';keep.className='btn btn-primary';keep.textContent='Tiếp tục chỉnh sửa';keep.addEventListener('click',()=>{warning.remove();if(previous?.isConnected)previous.focus();});
    const discard=document.createElement('button');discard.type='button';discard.className='btn btn-outline-danger';discard.textContent='Đóng và bỏ thay đổi';discard.addEventListener('click',()=>{discardAllowed.add(element);bootstrap.Modal.getInstance(element)?.hide();});
    actions.append(keep,discard);warning.append(title,text,actions);element.querySelector('.modal-body').prepend(warning);keep.focus();warning.scrollIntoView({block:'nearest',behavior:window.EduConnect.motionBehavior()});
  }
  function pendingLabel(button){
    if(button?.dataset.loadingText)return button.dataset.loadingText;
    const label=button?.textContent.trim()||'';
    if(/Chuyển vai trò/.test(label))return 'Đang chuyển…';
    if(/Gửi|Nộp/.test(label))return /Nộp/.test(label)?'Đang nộp…':'Đang gửi…';
    if(/Duyệt/.test(label))return 'Đang duyệt…';
    if(/Lưu/.test(label))return 'Đang lưu…';
    return 'Đang xử lý…';
  }
  const toast = window.EduConnect.toast;
  function errors(form, problem) {
    form.querySelectorAll('.ui-field-error,.ui-error-summary').forEach(node=>node.remove());
    const editableFields = form.querySelector('input:not([type="hidden"]):not([type="submit"]):not([type="button"]):not([type="reset"]):not(:disabled),select:not(:disabled),textarea:not(:disabled)');
    if (!editableFields) {
      const messages = Object.values(problem.errors || {}).flat().filter(Boolean);
      toast([...new Set(messages)].join(' ') || problem.message || 'Chưa thể thực hiện. Vui lòng thử lại.', 'error');
      return;
    }
    form.querySelectorAll('[aria-invalid="true"]').forEach(input=>{input.removeAttribute('aria-invalid');input.classList.remove('is-invalid');input.setAttribute('aria-describedby',(input.getAttribute('aria-describedby')||'').split(' ').filter(id=>!id.startsWith('ui-error-')).join(' '));});
    const summary=document.createElement('div');summary.className='ui-error-summary';summary.setAttribute('role','alert');summary.tabIndex=-1;
    const title=document.createElement('strong');title.textContent='Chưa lưu được';summary.append(title);
    const list=document.createElement('ul');let index=0;const globalMessages=new Set();
    for(const [name,raw] of Object.entries(problem.errors||{'':[problem.message||'Chưa thể lưu. Vui lòng thử lại.']})){
      const messages=[...new Set(raw)];
      const input=name?[...form.elements].find(input=>input.name===name):null;
      const item=document.createElement('li');
      if(input){
        const error=document.createElement('span');error.id='ui-error-'+Date.now()+'-'+index++;error.className='ui-field-error invalid-feedback d-block';error.textContent=messages.join(' ');input.classList.add('is-invalid');input.setAttribute('aria-invalid','true');input.setAttribute('aria-describedby',((input.getAttribute('aria-describedby')||'')+' '+error.id).trim());
        (input.closest('.chat-compose-row,.grade-picker,.time-control') || input).insertAdjacentElement('afterend',error);
        const timeButton=input.closest('.time-control')?.querySelector('[data-time-open]');if(timeButton){timeButton.setAttribute('aria-invalid','true');timeButton.setAttribute('aria-describedby',error.id);}
      }else for(const message of messages){if(globalMessages.has(message))continue;globalMessages.add(message);const entry=document.createElement('li');entry.textContent=message;list.append(entry);}
    }
    if(list.childElementCount){summary.append(list);form.prepend(summary);summary.focus();}
    else (form.querySelector('[data-time-open][aria-invalid="true"]')||form.querySelector('[aria-invalid="true"]'))?.focus();
  }
  async function open(url,title,source) {
    if(!modal)return;
    const target=new URL(url,location.href);if(target.origin!==location.origin)return;
    trigger=source;request?.abort();const controller=new AbortController();request=controller;
    document.getElementById('workspace-modal-title').textContent=title;
    content.replaceChildren();const loading=document.createElement('p');loading.className='modal-loading';loading.textContent='Đang tải…';content.append(loading);content.setAttribute('aria-busy','true');modal.show();
    try{
      const response=await fetch(target,{headers:{'X-Requested-With':'XMLHttpRequest','X-Edu-Modal':'true'},signal:controller.signal});
      if(!response.ok){const problem=await response.json().catch(()=>({message:'Không thể mở nội dung. Hãy thử lại.'}));throw new Error(problem.message||'Không thể mở nội dung.');}
      const html=await response.text();if(request!==controller)return;
      const template=document.createElement('template');template.innerHTML=html;
      template.content.querySelectorAll('script,noscript').forEach(script=>script.remove());
      template.content.querySelectorAll('[data-page-back],a').forEach(link=>{
        if(link.hasAttribute('data-page-back')||link.hasAttribute('data-bs-dismiss')||/^(?:←\s*)?(?:Quay lại|Về lớp học|Về quản lý hồ sơ|Buổi học|Bài tập của lớp|Danh sách buổi học)(?:\s|$)/.test(link.textContent.trim()))link.remove();
      });
      const heading=template.content.querySelector('h1');if(heading){document.getElementById('workspace-modal-title').textContent=heading.textContent;heading.remove();}
      template.content.querySelectorAll('form').forEach(form=>{if(!form.getAttribute('action'))form.setAttribute('action',target.href);});
      content.replaceChildren(template.content);content.dataset.url=target.href;
      window.EduConnect?.init(content);
      rememberForms(content);
      content.querySelector('input:not([type="hidden"]),select,textarea,button,a')?.focus();
    }catch(error){
      if(error.name!=='AbortError'&&request===controller){
        const message=document.createElement('p');message.setAttribute('role','alert');
        message.textContent=error instanceof TypeError?'Không tải được biểu mẫu. Kiểm tra kết nối rồi thử lại.':window.EduConnect.errorMessage(error);
        const retry=document.createElement('button');retry.type='button';retry.className='btn btn-outline-primary';retry.textContent='Thử lại';
        retry.addEventListener('click',()=>open(target.href,title,source));
        content.replaceChildren(message,retry);retry.focus();
      }
    }
    finally{if(request===controller){request=null;content.removeAttribute('aria-busy');}}
  }
  document.addEventListener('click',event=>{
    const link=event.target.closest('a[data-modal]');
    if(!link||event.ctrlKey||event.metaKey||event.shiftKey||event.altKey||!modal)return;
    event.preventDefault();open(link.href,link.textContent.trim(),link);
  });
  document.addEventListener('submit',async event=>{
    const form=event.target;
    if(form.hasAttribute('data-modal-form') && form.method.toLowerCase()==='get'){
      if(event.defaultPrevented)return;
      event.preventDefault();
      const validation=window.EduConnect.validateForm?.(form,event.submitter)||{};
      if(Object.keys(validation).length){errors(form,{errors:validation});return;}
      const url=window.EduConnect.formUrl(form);
      url.search=new URLSearchParams(new FormData(form)).toString();
      open(url,'Xác nhận người được mời',event.submitter);
      return;
    }
    if(form.id==='compare-form'){
      if(event.defaultPrevented)return;
      const values=new FormData(form);if(!values.getAll('ids').length)return;
      event.preventDefault();const url=window.EduConnect.formUrl(form);url.search=new URLSearchParams(values).toString();open(url,'So sánh lựa chọn',event.submitter);return;
    }
    if(event.defaultPrevented||form.method.toLowerCase()!=='post')return;
    const target=window.EduConnect.formUrl(form,event.submitter);if(target.origin!==location.origin)return;
    event.preventDefault();if(form.dataset.submitting)return;
    const clientErrors=window.EduConnect.validateForm?.(form,event.submitter)||{};
    if(Object.keys(clientErrors).length){errors(form,{errors:clientErrors});return;}
    const otherChanges = window.EduConnect.hasUnsavedChanges?.(form);
    if(otherChanges && !await window.EduConnect.confirmPageLeave())return;
    const button=event.submitter;const data=new FormData(form);if(button?.name)data.append(button.name,button.value);
    const submittedFingerprint=fingerprint(form);
    const inModal=!!form.closest('#workspace-modal');const label=button?.innerHTML;const oldMinWidth=button?.style.minWidth;
    form.dataset.submitting='true';form.setAttribute('aria-busy','true');if(button){button.style.minWidth=button.getBoundingClientRect().width+'px';button.disabled=true;button.textContent=pendingLabel(button);}if(inModal)saving=true;
    try{
      const response=await fetch(target,{method:'POST',body:data,headers:{'X-Requested-With':'XMLHttpRequest',...(inModal?{'X-Edu-Modal':'true'}:{})}});
      const result=await response.json().catch(()=>({ok:false,message:response.status===400?'Phiên biểu mẫu không còn hợp lệ. Hãy tải lại trang trước khi thử lại.':'Chưa thể xử lý yêu cầu. Thông tin bạn nhập vẫn được giữ lại.'}));
      if(!response.ok||!result.ok){errors(form,result);return;}
      baselines.set(form,submittedFingerprint);
      completedForms.add(form);
      if(inModal&&form.hasAttribute('data-mark-all-notices')){
        saving=false;
        await open(new URL('/Home/ThongBao',location.href),'Thông báo',trigger);
        if(result.message)toast(result.message);
        return;
      }
      if(await window.EduConnect.afterAjaxSubmit?.(form,result,data))return;
      if(otherChanges && (inModal || result.redirectUrl))window.EduConnect.resetPageChanges();
      if(result.message)sessionStorage.setItem('educonnect:toast',result.message);
      if((form.hasAttribute('data-follow-redirect') || button?.hasAttribute('data-follow-redirect')) && result.redirectUrl){
        const redirect=new URL(result.redirectUrl,location.href);
        if(redirect.origin===location.origin){window.EduConnect.resetPageChanges();location.assign(redirect);return;}
      }
      if(inModal){saving=false;modal.hide();if(!result.message&&result.redirectUrl){const redirect=new URL(result.redirectUrl,location.href);if(redirect.origin===location.origin)location.assign(redirect);}else location.reload();}
      else if(result.redirectUrl){const redirect=new URL(result.redirectUrl,location.href);if(redirect.origin===location.origin)location.assign(redirect);}
      else {toast(result.message);sessionStorage.removeItem('educonnect:toast');}
    }catch(error){errors(form,{message:'Kết nối bị gián đoạn. Kiểm tra mạng rồi thử lại; dữ liệu vẫn được giữ nguyên.'});}
    finally{delete form.dataset.submitting;completedForms.delete(form);form.removeAttribute('aria-busy');if(button){button.disabled=false;button.innerHTML=label;button.style.minWidth=oldMinWidth;}if(inModal)saving=false;}
  });
  document.addEventListener('show.bs.modal',event=>{if(event.target.id==='connection-request-modal')event.target.querySelectorAll('form').forEach(form=>baselines.set(form,fingerprint(form)));});
  document.addEventListener('hide.bs.modal',event=>{if(!['workspace-modal','connection-request-modal'].includes(event.target.id))return;if(saving||[...event.target.querySelectorAll('form[data-submitting]')].some(form=>!completedForms.has(form))){event.preventDefault();return;}confirmDiscard(event.target,event);if(!event.defaultPrevented&&event.target===modalElement)request?.abort();});
  document.addEventListener('hidden.bs.modal',event=>{event.target.querySelector('[data-discard-warning]')?.remove();if(event.target.id==='connection-request-modal')event.target.querySelectorAll('form').forEach(form=>{form.reset();baselines.set(form,fingerprint(form));});});
  modalElement?.addEventListener('hidden.bs.modal',()=>{content.replaceChildren();trigger?.focus();});
  window.EduConnect.showFormErrors=errors;
  window.EduConnect.toast=toast;
  window.EduConnect.closeModal=()=>{saving=false;modal?.hide();};
  window.EduConnect.hasUnsavedChanges=excluded=>[...document.querySelectorAll('form[method="post"],form[method="POST"]')].some(form=>form!==excluded&&baselines.has(form)&&fingerprint(form)!==baselines.get(form));
  window.EduConnect.resetPageChanges=()=>document.querySelectorAll('form[method="post"],form[method="POST"]').forEach(form=>baselines.set(form,fingerprint(form)));
  window.EduConnect.resetChatChanges=form=>{if(form)baselines.set(form,fingerprint(form,true));};
  window.EduConnect.rememberForms=rememberForms;
  document.addEventListener('DOMContentLoaded',()=>rememberForms(document));
})();
