" ============================================
" Plugins
" ============================================
call plug#begin('~/.local/share/nvim/plugged')

Plug 'catppuccin/vim', { 'as': 'catppuccin' }
Plug 'neoclide/coc.nvim', { 'branch': 'release' }
call plug#end()

" Auto-install missing plugins on first launch, then prompt to restart
autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
  \| PlugInstall --sync | echo 'Plugins installed — please restart vim'
\| endif

silent! colorscheme catppuccin_mocha

" ============================================
" Basics
" ============================================
set nocompatible
filetype plugin indent on
syntax on

set number relativenumber
set tabstop=4 shiftwidth=4 expandtab
set smartindent autoindent
set incsearch hlsearch ignorecase smartcase
set scrolloff=8
set sidescrolloff=8
set signcolumn=yes
set cursorline
set mouse=a
set clipboard=unnamedplus
set splitbelow splitright
set hidden
set noswapfile nobackup nowritebackup
set updatetime=300
set timeoutlen=500
set encoding=utf-8
set termguicolors
set wildmenu
set wildmode=longest:full,full
set completeopt=menuone,noselect
set shortmess+=c
set noshowmode              " status line handles this
set wrap linebreak          " soft wrap, don't break words
set formatoptions-=ro       " don't auto-repeat comments

" Persistent undo (survives vim restarts)
set undofile
set undodir=~/.local/share/nvim/undodir
silent! call mkdir(expand('~/.local/share/nvim/undodir'), 'p')

" Spell files directory
silent! call mkdir(expand('~/.local/share/nvim/spell'), 'p')

" ============================================
" Leader
" ============================================
let mapleader=" "

" ============================================
" Navigation
" ============================================

" Language server navigation
nnoremap <silent> gd <Plug>(coc-definition)
nnoremap <silent> gf <Plug>(coc-reference)
nnoremap <silent> K :call ShowDocumentation()<CR>

function! ShowDocumentation()
    if CocAction('hasProvider', 'hover')
        call CocActionAsync('doHover')
    else
        call feedkeys('K', 'in')
    endif
endfunction

nnoremap <leader>o :CocOutline<CR>

" Window navigation (matches tmux)
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Buffer navigation
nnoremap <leader>bn :bnext<CR>
nnoremap <leader>bp :bprev<CR>
nnoremap <leader>bd :bdelete<CR>
nnoremap <leader>bl :ls<CR>

" Tab navigation
nnoremap <leader>tn :tabnext<CR>
nnoremap <leader>tp :tabprev<CR>
nnoremap <leader>tc :tabnew<CR>

" ============================================
" Editing
" ============================================

" Quick save / quit
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>Q :qa!<CR>

" Clear search highlight
nnoremap <leader><space> :nohlsearch<CR>

" Move lines up/down in visual mode
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

" Keep cursor centered on search / join
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap J mzJ`z

" Don't lose register on paste in visual
xnoremap <leader>p "_dP

" Quick replace word under cursor
nnoremap <leader>r :%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>

" ============================================
" Netrw (built-in file explorer)
" ============================================
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25
let g:netrw_altv = 1
nnoremap <leader>e :Lexplore<CR>

" ============================================
" Status line (no plugins needed)
" ============================================
set laststatus=2

function! GitBranch()
  " List form runs git without a shell: works with cmd.exe on Windows and paths with spaces
  let l:out = systemlist(['git', '-C', expand('%:p:h'), 'rev-parse', '--abbrev-ref', 'HEAD'])
  return (v:shell_error == 0 && len(l:out)) ? '  ' . l:out[0] . ' ' : ''
endfunction

set statusline=
set statusline+=\ %f                " file path
set statusline+=\ %m%r%h%w          " modified/readonly flags
set statusline+=%{GitBranch()}      " git branch
set statusline+=%=                  " right align
set statusline+=\ %y                " file type
set statusline+=\ %l:%c             " line:column
set statusline+=\ [%L]              " total lines
set statusline+=\ %p%%\             " percentage

" ============================================
" File type settings
" ============================================

" C / C++ (42 style: tabs, 4-wide)
autocmd FileType c,cpp setlocal tabstop=4 shiftwidth=4 noexpandtab

" Web (2-space indent)
autocmd FileType javascript,typescript,typescriptreact,json,html,css,yaml
  \ setlocal tabstop=2 shiftwidth=2 expandtab

" Makefiles need tabs
autocmd FileType make setlocal noexpandtab

" Markdown
autocmd FileType markdown setlocal spell spelllang=en_us,de wrap linebreak

" ============================================
" Quality of life
" ============================================

" Trim trailing whitespace on save
autocmd BufWritePre * :%s/\s\+$//e

" Return to last edit position when opening files
autocmd BufReadPost * if line("'\"") > 0 && line("'\"") <= line("$") | exe "normal! g`\"" | endif

" Highlight yanked text briefly
if exists('##TextYankPost')
  autocmd TextYankPost * silent! lua vim.highlight.on_yank({higroup="IncSearch", timeout=200})
endif

" Auto-create parent directories on save
autocmd BufWritePre * call mkdir(expand('<afile>:p:h'), 'p')

" ============================================
" Quickfix navigation
" ============================================
nnoremap <leader>cn :cnext<CR>zz
nnoremap <leader>cp :cprev<CR>zz
nnoremap <leader>co :copen<CR>
nnoremap <leader>cc :cclose<CR>
