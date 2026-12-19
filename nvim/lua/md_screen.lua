local M = {}
local api = vim.api
local term = require("snacks.image.terminal")
local active
local root = vim.fn.stdpath("config") .. "/md-screen"
local function open()
  if active then active.close() return end
  if vim.bo.filetype ~= "markdown" then return vim.notify("请在 Markdown 文件中打开预览") end
  if not term.env().supported then return vim.notify("未检测到终端图像支持，可使用 Space c p") end
  local left, src = api.nvim_get_current_win(), api.nvim_get_current_buf()
  if api.nvim_win_get_width(left)<65 then return vim.notify("请先放大编辑窗口") end
  if vim.fn.executable("node") == 0 or not vim.uv.fs_stat(root .. "/node_modules/puppeteer-core/package.json") then
    local install = "npm ci --prefix " .. vim.fn.shellescape(root)
    return vim.notify("Markdown 终端预览需要 Node.js 和 npm 依赖，请运行 " .. install, vim.log.levels.WARN)
  end
  local app = require("lazy.core.config").plugins["markdown-preview.nvim"].dir .. "/app"
  local buf = api.nvim_create_buf(false,true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].buftype = "nofile"
  api.nvim_buf_set_lines(buf,0,-1,false,{"  正在渲染…"})
  vim.bo[buf].modifiable = false
  local win = api.nvim_open_win(buf,false,{split="right",win=left,style="minimal"})
  local previousScroll=vim.b[src].snacks_scroll
  vim.b[src].snacks_scroll=false
  vim.b[buf].snacks_scroll=false
  local wo = vim.wo[win]
  wo.winbar,wo.statuscolumn,wo.signcolumn,wo.foldcolumn = "","","no","0"
  wo.number,wo.relativenumber,wo.cursorline,wo.wrap = false,false,false,false
  wo.fillchars = "eob: "
  local group = api.nvim_create_augroup("MarkdownScreenLive",{clear=true})
  local s = {offset=0, revision=0}
  active = s
  local w,h,x,y,tileRows,tileHeight
  local base = math.random(1000000,15000000)
  local visible, cached = {}, {}
  local function erase(i,free)
    term.request({a="d",d=free and "I" or "i",i=base+i})
  end
  function s.close()
    if active ~= s then return end
    active = nil
    M.close=nil
    if api.nvim_buf_is_valid(src) then vim.b[src].snacks_scroll=previousScroll end
    api.nvim_del_augroup_by_id(group)
    if s.job then pcall(s.job.write,s.job,nil) end
    for i in pairs(cached) do erase(i,true) end
    if api.nvim_win_is_valid(win) then pcall(api.nvim_win_close,win,true) end
  end
  local function send(i)
    local img = s.images[i]
    for pos=1,#img,4096 do
      local opts = pos==1 and {a="t",f=100,i=base+i} or {}
      opts.m = pos+4096<=#img and 1 or 0
      opts.data = img:sub(pos,pos+4095)
      term.request(opts)
    end
  end
  local function settop(id,line)
    local v=vim.fn.getwininfo(id)[1]
    if not v or v.topline==line then return end
    api.nvim_win_call(id,function()
      local view=vim.fn.winsaveview()
      local last=api.nvim_buf_line_count(api.nvim_win_get_buf(id))
      local pad=math.min(vim.wo[id].scrolloff,math.floor(v.height/3))
      if pad<0 then pad=math.min(vim.o.scrolloff,math.floor(v.height/3)) end
      local row=math.max(line+pad,math.min(view.lnum,line+v.height-pad-1))
      if id==win or view.lnum<line+pad or view.lnum>line+v.height-pad-1 then
        view.lnum=math.min(last,id==win and line or row)
        view.col=0
      end
      view.topline=line
      view.skipcol=0
      vim.fn.winrestview(view)
    end)
  end
  wo.scrolloff=0
  wo.wrap=false
  local requestTiles
  local function draw(offset,force)
    if active ~= s or not s.images then return end
    local old = s.offset
    s.offset = math.max(0, math.min(math.max(0,s.rows-h),math.floor(offset)))
    if s.loading and s.messageRow~=s.offset then
      vim.bo[buf].modifiable=true
      api.nvim_buf_set_lines(buf,s.messageRow,s.messageRow+1,false,{""})
      api.nvim_buf_set_lines(buf,s.offset,s.offset+1,false,{"  正在渲染…"})
      vim.bo[buf].modifiable=false
      s.messageRow=s.offset
    end
    settop(win,s.offset+1)
    if not force and old==s.offset then return end
    local first = math.floor(s.offset/tileRows)+1
    local last = math.min(s.total,math.ceil((s.offset+h)/tileRows))
    s.first,s.last=first,last
    for i in pairs(s.images) do
      if i<first-3 or i>last+3 then s.images[i]=nil end
    end
    for i=first,last do
      if not s.images[i] then
        requestTiles(false)
        return
      end
    end
    if s.loading then
      s.loading=false
      vim.bo[buf].modifiable=true
      api.nvim_buf_set_lines(buf,s.messageRow,s.messageRow+1,false,{""})
      vim.bo[buf].modifiable=false
    end
    -- Retain neighbouring tiles across scroll reversals.
    for i in pairs(cached) do
      if s.images[i]~=cached[i] or i<first-2 or i>last+2 then
        erase(i,true)
        cached[i],visible[i]=nil,nil
      elseif visible[i] and (i<first or i>last) then
        erase(i,false)
        visible[i]=nil
      end
    end
    for i=first,last do
      if not cached[i] then send(i) cached[i]=s.images[i] end
    end
    term.write("\27".."7")
    for i=first,last do
      visible[i]=true
      local start = (i-1)*tileRows
      local from = math.max(start,s.offset)
      local to = math.min(start+tileRows,s.offset+h,s.rows)
      local top = math.floor((from-start)*tileHeight/tileRows)*2
      local bottom = math.min(s.height-(i-1)*tileHeight*2,math.floor((to-start)*tileHeight/tileRows)*2)
      term.set_cursor({y+1+from-s.offset,x})
      term.request({a="p",i=base+i,p=1,x=0,y=top,w=s.width*16,h=bottom-top,c=w,r=to-from,C=1,z=50})
    end
    term.write("\27".."8")
    local epoch=s.images
    vim.defer_fn(function()
      if active==s and epoch==s.images and first==s.first and last==s.last then requestTiles(true) end
    end,100)
  end
  local function valid()
    return active==s and api.nvim_win_is_valid(left) and api.nvim_win_is_valid(win)
      and api.nvim_win_get_buf(left)==src and api.nvim_win_get_buf(win)==buf
  end
  local function sync(force,editing)
    if not valid() or not s.images or api.nvim_win_get_tabpage(win)~=api.nvim_get_current_tabpage() then return end
    local view = vim.fn.getwininfo(left)[1]
    local line = view.topline
    if editing then line=api.nvim_win_get_cursor(left)[1] end
    if line<=1 then return draw(0,force) end
    if not editing and view.botline>=api.nvim_buf_line_count(src) then return draw(s.rows,force) end
    local a,b = 1,0
    for _,point in ipairs(s.anchors) do
      if point[1]>line then
        b = b+(point[2]-b)*(line-a)/(point[1]-a)
        break
      end
      a,b = point[1],point[2]
    end
    local target=b*tileRows/tileHeight-1
    if editing then
      if target>=s.offset and target<s.offset+h-3 then target=s.offset
      else target=target-h*0.45 end
    end
    draw(target,force)
  end
  local function clear()
    for i in pairs(cached) do erase(i,true) end
    visible,cached={},{}
  end
  local render
  requestTiles=function(prefetch)
    if s.stale or not valid() or s.busy or not s.job or not s.first or not s.images then return end
    if api.nvim_get_current_tabpage()~=api.nvim_win_get_tabpage(win) then return end
    local tiles={}
    for i=s.first,s.last do
      if not s.images[i] then tiles[#tiles+1]=i end
    end
    if #tiles==0 and prefetch then
      for _,i in ipairs({s.last+1,s.first-1}) do
        if i>=1 and i<=s.total and not s.images[i] then tiles[#tiles+1]=i end
      end
    end
    if #tiles==0 then return end
    s.busy={tiles=tiles}
    s.job:write(vim.json.encode({tiles=tiles}).."\n")
  end
  local function receive(line)
    if not valid() then return end
    local req=s.busy
    s.busy=nil
    if not req then return end
    local ok,data=pcall(vim.json.decode,line)
    if not ok or data.error then
      vim.notify("Markdown 预览失败 "..tostring(ok and data.error or data),vim.log.levels.ERROR)
    elseif req.tiles then
      local repaint=false
      for k,i in ipairs(req.tiles) do
        s.images[i]=data.images[k]
        if i>=s.first and i<=s.last then repaint=true end
      end
      if repaint and api.nvim_get_current_tabpage()==api.nvim_win_get_tabpage(win) then
        draw(s.offset,true)
      else
        requestTiles(false)
      end
    elseif req.width==w and req.tile==tileHeight then
      s.stale=false
      local rows=math.ceil(data.info[1]*tileRows/tileHeight)
      if not s.images or rows~=s.rows then
        vim.bo[buf].modifiable=true
        local lines={}
        for i=1,rows do lines[i]="" end
        if not s.images then s.loading=true end
        if s.loading then
          s.messageRow=0
          lines[1]="  正在渲染…"
        end
        api.nvim_buf_set_lines(buf,0,-1,false,lines)
        vim.bo[buf].modifiable=false
      end
      s.width,s.images,s.anchors=req.width,{},data.anchors
      s.tilePixels=tileHeight
      s.total=math.ceil(data.info[1]/tileHeight)
      table.insert(s.anchors,{req.count+1,data.info[1]})
      s.height,s.rows=data.info[1]*2,rows
      sync(true,req.editing)
    else
      s.stale=true
      s.pending=true
    end
    if s.pending and not s.busy then s.pending=nil render() end
  end
  local function start()
    local parts={}
    local tmpdir = vim.fn.stdpath("cache") .. "/md-screen-" .. vim.uv.os_get_passwd().uid
    vim.fn.mkdir(tmpdir, "p", 448)
    s.job=vim.system({vim.fn.exepath("node"),root.."/live.cjs",app},{
      env = { TMPDIR = tmpdir },
      stdin=true,stdout=function(err,chunk)
        if not chunk then return end
        local startpos=1
        while true do
          local e=chunk:find("\n",startpos,true)
          if not e then parts[#parts+1]=chunk:sub(startpos) break end
          parts[#parts+1]=chunk:sub(startpos,e-1)
          local line=table.concat(parts)
          parts={}
          vim.schedule(function() receive(line) end)
          startpos=e+1
        end
      end,
    },vim.schedule_wrap(function(res)
      s.job,s.busy=nil,nil
      if active==s then vim.notify("Markdown 渲染进程退出 "..(res.stderr or ""):sub(1,250),vim.log.levels.ERROR) end
    end))
  end
  render=function()
    if not valid() or not w or w<1 then return end
    if s.busy then s.pending=true return end
    s.pending=nil
    if not s.job then start() end
    local source=api.nvim_buf_get_lines(src,0,-1,false)
    s.busy={width=w,tile=tileHeight,count=#source,editing=s.editing and s.images~=nil}
    s.editing=false
    local request = {
      width = w * 8,
      theme = vim.o.background,
      tileHeight = tileHeight,
      source = table.concat(source, "\n"),
      filename = api.nvim_buf_get_name(src),
    }
    local ok = pcall(s.job.write, s.job, vim.json.encode(request) .. "\n")
    if not ok then
      s.job,s.busy=nil,nil
      vim.notify("Markdown 渲染进程已退出，请检查 Node/Chromium 环境",vim.log.levels.ERROR)
    end
  end
  local function refresh(delay)
    s.revision=s.revision+1
    local rev=s.revision
    vim.defer_fn(function() if active==s and rev==s.revision then render() end end,delay)
  end
  local function layout()
    if active~=s then return end
    if not valid() then return s.close() end
    if api.nvim_win_get_tabpage(win)~=api.nvim_get_current_tabpage() then clear() return end
    local v=vim.fn.getwininfo(win)[1]
    local dim=term.size()
    local step=16*dim.cell_height/dim.cell_width
    if not(step>8 and step<80) then step=32 end
    local rows=math.max(4,math.floor(768/step))
    local pixels=math.floor(rows*step/2)
    local changed=w~=v.width-v.textoff or pixels~=tileHeight or rows~=tileRows
    x,y=v.wincol-1+v.textoff,v.winrow-1+(v.winbar or 0)
    w,h=v.width-v.textoff,v.height
    tileRows,tileHeight=rows,pixels
    if changed then
      s.stale=true
      if s.images and s.tilePixels==pixels then sync(true) end
      refresh(s.images and 280 or 10)
    else sync(true) end
  end
  local function on(events,opts)
    opts.group=group
    api.nvim_create_autocmd(events,opts)
  end
  local function reverse(offset)
    if not valid() or not s.images then return end
    draw(offset)
    local target=(s.offset+1)*tileHeight/tileRows
    local line,top=1,0
    for _,pt in ipairs(s.anchors) do
      if pt[2]>target then
        line=line+(pt[1]-line)*(target-top)/(pt[2]-top)
        break
      end
      line,top=pt[1],pt[2]
    end
    if s.offset==0 then line=1 end
    if s.offset>0 and s.offset>=s.rows-h then
      local last=api.nvim_buf_line_count(src)
      line=last
      while line>1 and api.nvim_win_text_height(left,{start_row=line-2,end_row=last-1}).all<=api.nvim_win_get_height(left) do
        line=line-1
      end
    end
    settop(left,math.max(1,math.min(api.nvim_buf_line_count(src),math.floor(line+0.5))))
    s.ignore=vim.fn.getwininfo(left)[1].topline
  end
  local function scroll()
    if not valid() or not s.images or s.queued then return end
    s.queued=true
    vim.defer_fn(function()
      s.queued=false
      if not valid() or not s.images then return end
      local right=vim.fn.getwininfo(win)[1].topline-1
      local top=vim.fn.getwininfo(left)[1].topline
      if right~=s.offset then reverse(right)
      elseif top~=s.ignore then s.ignore=nil sync(false) end
    end,24)
  end
  on("WinScrolled",{callback=scroll})
  on({"WinResized","VimResized","TabEnter","BufWinEnter","BufWinLeave"},{
    callback=function() vim.schedule(layout) end})
  on("TabLeave",{callback=clear})
  -- Raw edits, including changes while completion or insert mode is active.
  api.nvim_buf_attach(src,false,{on_lines=function()
    if active~=s then return true end
    if s.editQueued then return end
    s.editQueued=true
    vim.defer_fn(function()
      s.editQueued=false
      if valid() then s.editing=true render() end
    end,130)
  end,on_reload=function() vim.schedule(function() if valid() then render() end end) end})
  on("WinClosed",{pattern={tostring(left),tostring(win)},callback=function() vim.schedule(s.close) end})
  on("VimLeavePre",{callback=s.close})
  for _,key in ipairs({"q","<Esc>","<leader>mp"}) do
    vim.keymap.set("n",key,s.close,{buffer=buf,silent=true})
  end
  for key,n in pairs({j=1,k=-1,["<Down>"]=1,["<Up>"]=-1,
    ["<C-d>"]=0.5,["<C-u>"]=-0.5,gg=-1e6,G=1e6}) do
    vim.keymap.set("n",key,function()
      reverse(s.offset+(math.abs(n)==0.5 and n*h or n)*vim.v.count1)
    end,{buffer=buf,silent=true})
  end
  M.close=s.close
  layout()
end
function M.setup()
  api.nvim_create_user_command("MarkdownScreen",open,{})
  local function bind(buf)
    vim.keymap.set("n","<leader>mp",open,{buffer=buf,desc="Markdown terminal preview"})
  end
  api.nvim_create_autocmd("FileType",{group=api.nvim_create_augroup("MarkdownScreen",{clear=true}),pattern="markdown",callback=function(ev) bind(ev.buf) end})
  for _,b in ipairs(api.nvim_list_bufs()) do
    if api.nvim_buf_is_loaded(b) and vim.bo[b].filetype=="markdown" then bind(b) end
  end
end
return M
