(() => {
 'use strict';
 const ui=window.EduConnect;
 if(!ui||!document.querySelector('[data-live-profile]'))return;
 let busy=false,again=false;
 const editing=root=>root.querySelector('.profile-edit-fields:not(:disabled),[data-submitting]');
 async function refresh(){
  if(document.hidden)return;
  if(busy){again=true;return;}
  const root=document.querySelector('[data-live-profile]');
  if(!root)return;
  busy=true;
  const url=location.href;
  try{
   const response=await fetch(url,{headers:{'X-Requested-With':'XMLHttpRequest','X-Edu-Partial':'true','X-Edu-Background':'true'},cache:'no-store'});
   if(!response.ok)return;
   const doc=new DOMParser().parseFromString(await response.text(),'text/html');
   const fresh=doc.getElementById(root.id);
   if(!fresh||!root.isConnected||location.href!==url||fresh.dataset.version===root.dataset.version)return;
   if(editing(root)){
    if(!root.querySelector('[data-profile-update]')){
     const notice=document.createElement('p');notice.dataset.profileUpdate='';notice.className='discard-warning';notice.setAttribute('role','status');
     notice.textContent='Hồ sơ có cập nhật mới. Nội dung bạn đang chỉnh sửa vẫn được giữ. Hãy xem cập nhật trước khi gửi lại.';
     const link=document.createElement('a');link.className='btn btn-outline-primary btn-sm ms-2';link.href=url;link.textContent='Xem cập nhật';
     notice.append(link);root.prepend(notice);
    }
    return;
   }
   fresh.querySelectorAll('script,noscript').forEach(node=>node.remove());
   const top=root.getBoundingClientRect().top;
   root.replaceWith(fresh);ui.init(fresh);
   window.scrollBy(0,fresh.getBoundingClientRect().top-top);
   ui.toast('Trạng thái hồ sơ đã được cập nhật.');
  }catch{
   // Giữ nguyên nội dung; thử lại khi kết nối phục hồi.
  }finally{
   busy=false;
   if(again){again=false;queueMicrotask(refresh);}
  }
 }
 const unsubscribe=window.EduRealtime?.subscribe(event=>{
  if(event.type==='resync'||event.type==='update'&&event.data.loai==='HoSo')refresh();
 });
 const timer=setInterval(refresh,30000);
 document.addEventListener('visibilitychange',()=>{if(!document.hidden)refresh();});
 window.addEventListener('pagehide',event=>{if(!event.persisted){clearInterval(timer);unsubscribe?.();}});
})();
