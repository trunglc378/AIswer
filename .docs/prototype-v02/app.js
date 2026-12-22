'use strict'
const $ = id => document.getElementById(id)
const on = (id,fn) => $(id).onclick = fn
const show = msg => $('status').textContent = msg
const modal = document.querySelector('dialog')
let pending
function review(text,action,session=false){
  $('preview').textContent = text
  $('faults').hidden = !session
  pending = action
  modal.showModal()
}
function stop(reason){
  pending = null
  modal.close()
  show(reason)
}
on('cancel',()=>stop('Đã hủy.'))
modal.oncancel = ()=>$('cancel').click()
on('disconnect',()=>stop('Đã ngắt kết nối.'))
on('expire',()=>stop('Phiên hết hạn.'))
on('approve',()=>{
  const run = pending
  if (!run) return
  stop('Đã duyệt.')
  $('count').textContent = Number($('count').textContent)+1
  run()
})
const tabs = document.querySelectorAll('nav button')
tabs.forEach((tab,i)=>tab.onclick = ()=>{
  tabs.forEach(t=>t.setAttribute('aria-pressed',t===tab))
  document.querySelectorAll('section').forEach((s,j)=>s.hidden = i!==j)
  show('Chỉ dùng dữ liệu giả.')
})
const profile = ()=>$('model').selectedOptions[0].text
on('send',()=>{
  const q = $('ask').value.trim()
  if(!q) return show('Hãy nhập câu hỏi.')
  const context = $('context').checked ? $('thread').firstElementChild.textContent : ''
  const dest = profile()
  review([dest,context,q].filter(Boolean).join('\n'),()=>{
    for(const line of ['Bạn · '+q, dest+' · Ví dụ mẫu với lực 6 N và vật 2 kg, a = 3 m/s².']){
      const p = document.createElement('p')
      p.textContent = line
      $('thread').append(p)
    }
    $('ask').value = ''
  })
})
for(const [id,value] of [['regionA','v = v₀ + at'],['regionB','F = ma']]){
  on(id,()=>{
    document.querySelectorAll('.sheet button').forEach(b=>b.setAttribute('aria-pressed',b.id===id))
    $('ocr').textContent = value
  })
}
on('vision',()=>{
  const region = $('ocr').textContent
  review(profile()+' · Chỉ ảnh chứa '+region,()=>show(region==='F = ma'?
    'Lực bằng khối lượng nhân gia tốc.':'Vận tốc biến thiên đều.'))
})
for(const id of ['plugin','mcp']){
  const use = $('use'+id)
  const name = $(id).previousElementSibling.textContent
  on(id,()=>{
    if(!use.disabled){
      use.disabled = true
      $(id).textContent = 'Cấp quyền'
      return show('Đã thu hồi.')
    }
    review(name+' · Cho đọc thẻ 1 trong phiên này.',()=>{
      use.disabled = false
      $(id).textContent = 'Thu hồi'
    })
  })
  use.onclick = ()=>review(name+' · Đọc thẻ 1',()=>{
    if(!use.disabled) show('Thẻ 1 · F = ma')
  })
}
const key = 'aiswer-v02-lesson'
function agenda(){
  const [time,state] = (sessionStorage.getItem(key)||'').split('|')
  $('agenda').textContent = time ? time+' · Ôn lực · '+state : 'Chưa có lịch.'
  $('resume').disabled = state!=='Đã dừng ở bước 2'
}
agenda()
on('schedule',()=>{
  const time = $('time').value
  if(!time) return show('Thiếu giờ học.')
  review('Lịch nội bộ · Ôn lực mỗi ngày lúc '+time+' và tạo điểm dừng mẫu.',()=>{
    sessionStorage.setItem(key,time+'|Đã dừng ở bước 2')
    agenda()
  })
})
on('resume',()=>{
  const checkpoint = sessionStorage.getItem(key)
  review('Ôn lực · Tiếp tục bước 2 tại máy. Không chạy lại bước 1.',()=>{
    sessionStorage.setItem(key,checkpoint.split('|')[0]+'|Đã ôn bước 2')
    agenda()
    show('Bước 2 · Tính lực tác dụng lên vật 2 kg.')
  })
})
on('share',()=>review('Bảng chia sẻ hệ điều hành → Zalo · F = ma',()=>show('Đã mở bảng chia sẻ giả, chưa gửi.')))
for(const id of ['skydive','shell']){
  on(id,()=>{
    const n = $('sample').value
    if(!['1','2'].includes(n)) return show('Sai tham số.')
    if(id==='shell') review('Shell tại máy · Đọc tệp mẫu '+n+' bằng quyền thường',
      ()=>show('stdout · Tệp '+n+' hợp lệ | stderr · trống | exit 0'),true)
    else review('Skydive giả · Thẻ '+n+' · '+(n==='1'?'F = ma':'v = v₀ + at'),
      ()=>show('Skydive giả đã nhận thẻ '+n),true)
  })
}
