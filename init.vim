let mapleader = " "
let maplocalleader = " "

lua require('config')

nnoremap <silent> <leader>h ^
nnoremap <silent> <leader>l $
nnoremap <silent> <leader>b %
vnoremap <silent> <leader>h ^
vnoremap <silent> <leader>l $
vnoremap <silent> <leader>b %

nnoremap <silent> <C-j> 4j
vnoremap <silent> <C-j> 4j
nnoremap <silent> <C-k> 4k
vnoremap <silent> <C-k> 4k
nnoremap <silent> <C-u> 12k
vnoremap <silent> <C-u> 12k
nnoremap <silent> <C-d> 12j
vnoremap <silent> <C-d> 12j
