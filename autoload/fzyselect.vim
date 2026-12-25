fu! s:hi()
	sil! cal matchdelete(b:hi)
	let b:hi = matchaddpos(get(g:,'fzyselect_higroup','IncSearch'), [0]+flatten(map(range(line('w0'),line('w$')),{_,l->map(copy(get(b:pos,l-1,[])),{_,c->[l,byteidx(b:ms[l-1],c)+1]})}),1))
endfu
fu! fzyselect#applyfz(...) abort
	let [b:ms,b:pos;_] = a:000
	setl ma | exe '%d_ | res' min([len(b:ms), get(g:,'fzyselect_maxheight',10)])
	cal setline(1, b:ms) | doau TextChanged | setl noma
	cal s:hi() | cal setcursorcharpos(1,get(get(b:pos,0,[]),0)+1) | cal s:redr()
endfu
" Neovim with 'cmdheight' 0 leaves the old cursor and blank lines on the command
" line after a :redraw there: draw the line and its cursor again.
fu! s:redr()
	redr
	if has('nvim') && getcmdtype() !=# ''
		cal setcmdline(getcmdline(), getcmdpos()) | cal nvim__redraw(#{cursor: v:true, flush: v:true})
	en
endfu
let s:fz = {i->call('fzyselect#applyfz',empty(i)?[b:li,[]]:call(get(g:,'fzyselect_match','matchfuzzypos'),[b:li,i]))}
fu! fzyselect#input() abort
	au fzyselect CmdlineChanged <buffer> cal s:fz(getcmdline())
	au fzyselect CmdlineEnter <buffer> ++once cal s:redr()
	let b:i = input(get(g:,'fzyselect_prompt','>> '), b:i) | au! fzyselect CmdlineChanged <buffer>
endfu
fu! fzyselect#getitem(lnum='.') abort
	let i = index(b:li, getline(a:lnum)) | retu i<0?v:null:[b:items[i],i+1]
endfu
fu! fzyselect#cr(lnum='.') abort
	let [a, wid, Cb] = [(empty(b:ms)?0:fzyselect#getitem(a:lnum))??[v:null,v:null], b:wid, b:cb]
	au! fzyselect | clo | sil! cal win_gotoid(wid)
	cal call(Cb, a)
endfu
fu! fzyselect#swap(items) abort
	let b:items = copy(a:items)
	let b:li = map(copy(a:items), {_,i->get(b:opts,'format_item',{j->type(j)==1?j:string(j)})(i)..''}) | cal s:fz(b:i)
endfu
fu! fzyselect#start(items, opts, cb) abort
	if empty(a:items) | cal a:cb(v:null,v:null) | retu | en
	let wid = win_getid() | exe 'keepa' get(g:,'fzyselect_opener','bo new')
	setl bt=nofile bh=wipe noswf ft=fzyselect
	let [&l:stl,b:opts,b:cb,b:i,b:wid] = [substitute(get(a:opts,'prompt','Select'),'%','%%','g'),a:opts,a:cb,'',wid]
	cal fzyselect#swap(a:items)
	aug fzyselect | aug END | au fzyselect WinClosed <buffer> cal b:cb(v:null,v:null) | sil! cal win_gotoid(b:wid)
	au fzyselect WinScrolled <buffer> cal s:hi()
endfu
