if exists("b:current_syntax")
  finish
endif

" Keywords.
syntax keyword odinAsm asm
syntax keyword odinContext context
syntax keyword odinUsing using
syntax keyword odinTransmute transmute
syntax keyword odinCast cast
syntax keyword odinAutoCast auto_cast
syntax keyword odinDistinct distinct
syntax keyword odinWhere where

syntax keyword odinStruct struct
syntax keyword odinEnum enum
syntax keyword odinUnion union
syntax keyword odinBitField bit_field
syntax keyword odinBitSet bit_set
syntax keyword odinMatrix matrix

syntax keyword odinIf if
syntax keyword odinWhen when
syntax keyword odinDo do
syntax keyword odinFor for
syntax keyword odinSwitch switch
syntax keyword odinCase case
syntax keyword odinContinue continue
syntax keyword odinBreak break
syntax keyword odinFallthrough fallthrough

syntax keyword odinOrReturn or_return
syntax keyword odinOrElse or_else
syntax keyword odinOrBreak or_break
syntax keyword odinOrContinue or_continue

" These annotations are only highlighted inside comments.
syntax match odinTodo "\<TODO\>" contained
syntax match odinNote "\<NOTE\>" contained
syntax match odinXXX "\<XXX\>" contained
syntax match odinFixMe "\<FIXME\>" contained
syntax match odinNoCheckin "\<NOCHECKIN\>" contained
syntax match odinHack "\<HACK\>" contained

syntax keyword odinDataType string cstring string16 cstring16 bool b8 b16 b32 b64 rune any rawptr byte
syntax keyword odinDataType f16 f32 f64 f16le f16be f32le f32be f64le f64be
syntax keyword odinDataType u8 u16 u32 u64 u128 u16le u32le u64le u128le u16be u32be u64be u128be
syntax keyword odinDataType uint uintptr i8 i16 i32 i64 i128 i16le i32le i64le i128le i16be i32be i64be i128be int
syntax keyword odinDataType complex32 complex64 complex128 quaternion64 quaternion128 quaternion256 typeid
syntax keyword odinBool true false
syntax keyword odinNull nil
syntax keyword odinDynamic dynamic
syntax keyword odinMap map
syntax keyword odinProc proc
syntax keyword odinIn in
syntax keyword odinNotIn not_in
syntax keyword odinImport import nextgroup=odinPackageName skipwhite
syntax keyword odinForeign foreign nextgroup=odinImport,odinPackageName skipwhite
syntax match odinNoinit "---" display
syntax keyword odinPackage package nextgroup=odinPackageName skipwhite

syntax keyword odinReturn return
syntax keyword odinDefer defer

" Fallback for ordinary variable, parameter, and field identifiers. Defined
" before all other match rules so keywords, types, functions, constants, and
" package references take priority.
syntax match odinVariable "\<\h\w*\>" display

" The else in a compile-time `else when` branch belongs to the preprocessor
" conditional, rather than to an ordinary runtime `else` statement. Use matches
" for both forms because Vim keywords take priority over later match rules.
syntax match odinElse "\<else\>" display
syntax match odinWhenElse "\<else\>\ze\s*when\>" display

" Package declaration names, import/foreign aliases, and dot-qualified package
" member types (chained via nextgroup from odinPackageRef).
syntax match odinPackageName "\<\%(import\>\|_\>\)\@!\h\w*\>" contained display
syntax match odinPackageDot "\." contained nextgroup=odinPackageType skipwhite display
syntax match odinPackageType "\<\u\w*\l\w*\>\ze\%(\s*(\)\@!" contained display

" Strings and runes. Ordinary quoted literals cannot span lines; raw and
" triple-quoted literals can. Define triple-quoted forms last so that they take
" priority over the ordinary form at the same starting delimiter.
syntax match odinEscape display contained /\\\%([abefnrtv\\'"]\|[0-7]\{3}\|x[0-9A-Fa-f]\{2}\|u[0-9A-Fa-f]\{4}\|U[0-9A-Fa-f]\{8}\)/
syntax region odinRawString start=+`+ end=+`+
syntax region odinRawString start=+```+ end=+```+
syntax region odinCharacter start=+'+ skip=+\\\\\|\\'+ end=+'+ contains=odinEscape oneline
syntax region odinString start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=odinEscape oneline
syntax region odinString start=+"""+ skip=+\\\\\|\\"+ end=+"""+ contains=odinEscape

syntax match odinConstant "\v<[A-Z_][A-Z0-9_]*>" display
syntax match odinCompilerConstant "\<ODIN_[A-Z0-9_]*\>" display

" User-defined types (structs, enums, unions, bit_fields, bit_sets, matrices,
" distinct types, and type aliases):
" 1. Ada_Case / PascalCase identifiers not preceded by `.` or `->` and not
"    followed by `(` (package-qualified types are handled via odinPackageType).
" 2. Compound / struct literal constructors immediately followed by `{`.
" 3. Lowercase type names directly following pointer/slice/dynamic prefixes.
" 4. Explicit type declarations (`Name :: struct/enum/union/...`).
syntax match odinTypeName "\%(\%(\_^\|[^.]\)\.\s*\|->\)\@<!\<\u\w*\l\w*\>\ze\%(\s*(\)\@!" display
syntax match odinTypeName "\<\%(else\>\)\@!\h\w*\>\ze{" display
syntax match odinTypeName "\%(\%(\w\|)\|\]\)\@<!\^\|\[\^\=\]\|\[dynamic\]\)\@<=\<\h\w*\>\ze\%(\s*[.(]\)\@!" display
syntax match odinTypeDecl "\<\h\w*\>\ze\s*::\s*\%(\%(struct\|enum\|union\|bit_field\|bit_set\|matrix\|distinct\|#type\)\>\|map\s*\[\|\^\)" display

" Procedure declarations (including #force_inline/#force_no_inline, excluding
" #type procedure type aliases) and procedure calls.
syntax match odinFunctionDecl "\<\h\w*\>\ze\s*::\s*\%(#\%(type\>\)\@!\h\w*\s\+\)*\%(proc\|asm\)\>" display
syntax match odinFunctionCall "\<\h\w*\>\ze\s*(" display

" Predeclared procedures from base/builtin. Define them as matches after
" odinFunctionCall so direct calls win over odinFunctionCall, while selector
" calls (x.len(), x->len()), declarations, and field/variable names do not
" highlight as built-ins. Keep the older type/query groups separate so existing
" colorscheme overrides remain compatible.
syntax match odinSizeOf "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!size_of\>\ze\s*(" display
syntax match odinOffsetOf "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!offset_of\>\ze\s*(" display
syntax match odinTypeInfoOf "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!type_info_of\>\ze\s*(" display
syntax match odinTypeIdOf "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!typeid_of\>\ze\s*(" display
syntax match odinTypeOf "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!type_of\>\ze\s*(" display
syntax match odinAlignOf "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!align_of\>\ze\s*(" display
syntax match odinBuiltin "\<\%(\%(\%(\_^\|[^.]\)\.\|->\)\s*\)\@<!\%(len\|cap\|swizzle\|offset_of_selector\|offset_of_member\|offset_of_by_string\|complex\|quaternion\|real\|imag\|jmag\|kmag\|conj\|expand_values\|expand_to_tuple\|compress_values\|min\|max\|abs\|clamp\|soa_zip\|soa_unzip\|unreachable\|raw_data\)\>\ze\s*(" display
syntax cluster odinBuiltinProc contains=odinSizeOf,odinOffsetOf,odinTypeInfoOf,odinTypeIdOf,odinTypeOf,odinAlignOf,odinBuiltin
syntax match odinRange "\.\." display
syntax match odinHalfRange "\.\.<" display
syntax match odinFullRange "\.\.=" display
syntax match odinTernaryQMark "?" display
syntax match odinDeclaration "\:\:\?" display
syntax match odinDeclAssign ":=" display
syntax match odinReturnOp "->" display

" Decimal integers and floats, base-prefixed integers, IEEE-754 bit patterns,
" and imaginary literals. A dot is not consumed when it begins .., ..=, or ..<.
syntax match odinInteger "\<[0-9][0-9_]*\%(\w\)\@!" display
syntax match odinInteger "\<0d[0-9_]*[0-9][0-9_]*\%(\w\)\@!" display
syntax match odinHex "\<0x[0-9A-Fa-f_]*[0-9A-Fa-f][0-9A-Fa-f_]*\%(\w\)\@!" display
syntax match odinDoz "\<0z[0-9A-Ba-b_]*[0-9A-Ba-b][0-9A-Ba-b_]*\%(\w\)\@!" display
syntax match odinOct "\<0o[0-7_]*[0-7][0-7_]*\%(\w\)\@!" display
syntax match odinBin "\<0b[01_]*[01][01_]*\%(\w\)\@!" display
syntax match odinHexFloat "\<0h[0-9A-Fa-f_]*[0-9A-Fa-f][0-9A-Fa-f_]*\%(\w\)\@!" display
syntax match odinFloat "\%(\<[0-9][0-9_]*\.\%(\.\)\@![0-9_]*\%([eE][+-]\=[0-9_]*[0-9][0-9_]*\)\=\|\<[0-9][0-9_]*[eE][+-]\=[0-9_]*[0-9][0-9_]*\|\.[0-9][0-9_]*\%([eE][+-]\=[0-9_]*[0-9][0-9_]*\)\=\)\%(\w\)\@!" display
syntax match odinImaginary "\%(\<[0-9][0-9_]*\%(\.\%(\.\)\@![0-9_]*\)\=\%([eE][+-]\=[0-9_]*[0-9][0-9_]*\)\=\|\.[0-9][0-9_]*\%([eE][+-]\=[0-9_]*[0-9][0-9_]*\)\=\)[ijk]\%(\w\)\@!" display

" Attributes use either @name or a parenthesized, comma-separated list. Only
" delimiters and attribute names are special; values retain their normal groups.
syntax match odinAttribute "@\h\w*" display
syntax match odinAttributeName "\%(\%(@(\|,\)\_s*\)\@<=\h\w*" contained display
syntax region odinAttributeList matchgroup=odinAttribute start="@(" end=")" contains=odinAttributeName,odinString,odinRawString,odinCharacter,odinBool,odinNull,odinDataType,odinPackageRef,odinTypeName,odinDeclaredType,odinConstant,odinCompilerConstant,odinInteger,odinHex,odinDoz,odinOct,odinBin,odinHexFloat,odinFloat,odinImaginary,odinFunctionCall,@odinBuiltinProc,odinLineComment,odinBlockComment

syntax match odinAddressOf "&" display
syntax match odinDeref "\^" display

syntax match odinMacro "#\<\w\+\>" display
" File directives apply to the whole line. Keep their arguments in the same
" group so names such as dynamic-literals and global-context are not
" reinterpreted as ordinary Odin keywords.
syntax region odinFileTag start="^\s*\zs#+\h\%(\w\|-\)*" end="$" oneline contains=odinLineComment,odinBlockComment
" Highlight the complete build constraint without catching #+build-project-name.
syntax region odinBuildTag start="^\s*\zs#+build\%(\s\|$\)\@=" end="$" oneline contains=odinLineComment,odinBlockComment
syntax match odinTemplate "$\<\w\+\>" display

syntax match odinCommentNote "@\<\w\+\>" contained display
syntax region odinLineComment start=+\%(//\|#!\)+ end=+$+ contains=odinCommentNote,odinTodo,odinNote,odinXXX,odinFixMe,odinNoCheckin,odinHack,@Spell
syntax region odinBlockComment start=/\/\*/ end=/\*\// contains=odinBlockComment,odinCommentNote,odinTodo,odinNote,odinXXX,odinFixMe,odinNoCheckin,odinHack,@Spell

" Inline assembly templates (amd64, arm64, and riscv64). The instruction list
" is deliberately open-ended: the first identifier on an instruction line, or
" after a semicolon, is a mnemonic. This also handles keyword mnemonics such as
" `in` and newly added instructions without maintaining an architecture list.
syntax match odinAsmInstruction "^\s*\zs\h\w*" contained display
syntax match odinAsmInstruction "\%([;{]\s*\)\@<=\h\w*" contained display
syntax match odinAsmInstruction "\%(\.\h\w*:\s*\)\@<=\h\w*" contained display
syntax match odinAsmRegister "%\h\w*\%(\.\h\w*\)\=" contained display
syntax match odinAsmRegister "\%(=\s*\|\[\s*\|,\s*\|#clobber\s\+\|#preserve\s\+\)\@<=%\h\w*\%(\.\h\w*\)\=" display
syntax match odinAsmLabel "\%(\w\)\@<!\.\h\w*:\=" contained display
syntax cluster odinAsmLiteral contains=odinCharacter,odinInteger,odinHex,odinDoz,odinOct,odinBin,odinHexFloat,odinFloat,odinImaginary
syntax region odinAsmRegisterGroup contained transparent start="{" end="}" contains=odinAsmRegisterGroup,odinAsmRegister,@odinAsmLiteral,odinDataType,odinMacro,odinLineComment,odinBlockComment
syntax region odinAsmTemplate transparent start=+\%(\<asm\_s*\)\@<=(+ end=+}\@<=+ contains=odinAsmBody,odinAsmRegister,@odinAsmLiteral,odinDataType,odinStruct,odinEnum,odinUnion,odinBitField,odinBitSet,odinMatrix,odinDynamic,odinMap,odinProc,odinIn,odinNotIn,odinBool,odinNull,odinNoinit,odinVariable,odinPackageRef,odinTypeName,odinDeclaredType,odinConstant,odinCompilerConstant,odinString,odinRawString,odinMacro,odinTemplate,odinAttribute,odinAttributeList,odinFunctionCall,@odinBuiltinProc,odinDeclaration,odinDeclAssign,odinReturnOp,odinAddressOf,odinDeref,odinLineComment,odinBlockComment
syntax region odinAsmBody contained matchgroup=odinAsmDelimiter start=+{+ end=+}+ contains=@odinAsmLiteral,odinDataType,odinAsmInstruction,odinAsmRegister,odinAsmLabel,odinAsmRegisterGroup,odinMacro,odinLineComment,odinBlockComment

" Multiline strings and asm templates need their opening context when Vim
" repaints after scrolling.
syntax sync fromstart

highlight default link odinAsm Keyword
highlight default link odinContext Keyword
highlight default link odinUsing Keyword
highlight default link odinTransmute Keyword
highlight default link odinCast Keyword
highlight default link odinAutoCast Keyword
highlight default link odinDistinct Keyword
highlight default link odinReturn Keyword
highlight default link odinSwitch Keyword
highlight default link odinCase Keyword
highlight default link odinProc Keyword
highlight default link odinIn Keyword
highlight default link odinNotIn Keyword
highlight default link odinContinue Keyword
highlight default link odinBreak Keyword
highlight default link odinFallthrough Keyword
highlight default link odinSizeOf Keyword
highlight default link odinOffsetOf Keyword
highlight default link odinTypeOf Keyword
highlight default link odinTypeInfoOf Keyword
highlight default link odinTypeIdOf Keyword
highlight default link odinAlignOf Keyword
highlight default link odinBuiltin Keyword
highlight default link odinPackage Keyword
highlight default link odinOrReturn Keyword
highlight default link odinOrElse Keyword
highlight default link odinOrBreak Keyword
highlight default link odinOrContinue Keyword
highlight default link odinWhere Keyword

highlight default link odinImport Keyword
highlight default link odinForeign Keyword
highlight default link odinNoinit Constant
highlight default link odinDo Keyword
highlight default link odinDefer Keyword

highlight default link odinDynamic Operator
highlight default link odinMap Operator
highlight default link odinRange Operator
highlight default link odinHalfRange Operator
highlight default link odinFullRange Operator
highlight default link odinAddressOf Operator
highlight default link odinDeref Operator

highlight default link odinDeclaration Operator
highlight default link odinDeclAssign Operator
highlight default link odinTernaryQMark Operator
highlight default link odinReturnOp Operator

highlight default link odinString String
highlight default link odinRawString String
highlight default link odinCharacter Character
highlight default link odinEscape Special

highlight default link odinStruct Structure
highlight default link odinEnum Structure
highlight default link odinUnion Structure
highlight default link odinBitField Structure
highlight default link odinBitSet Structure
highlight default link odinMatrix Structure

highlight default link odinPackageName Include
highlight default link odinPackageRef odinPackageName
highlight default link odinPackageType odinTypeName
highlight default link odinTypeDecl odinTypeName
highlight default link odinDeclaredType odinTypeName
highlight default link odinTypeName Type

" odinVariable (and odinPackageDot) is intentionally left unlinked so variables
" render in the default foreground without copying Normal's background over
" CursorLine/Visual, and stay distinct from Function even in colorschemes
" where Function links to Identifier. Users/colorschemes may still link
" odinVariable (for example to Identifier) to customize it.

" :FunctionHighlighting
highlight default link odinFunctionDecl Function
highlight default link odinFunctionCall Function

highlight default link odinMacro Macro
highlight default link odinFileTag Macro
highlight default link odinBuildTag PreProc
highlight default link odinIf Conditional
highlight default link odinWhen PreProc
highlight default link odinWhenElse odinWhen
highlight default link odinElse Conditional
highlight default link odinFor Repeat

highlight default link odinLineComment Comment
highlight default link odinBlockComment Comment
highlight default link odinCommentNote Todo

highlight default link odinTodo Todo
highlight default link odinNote Todo
highlight default link odinXXX Todo
highlight default link odinFixMe Todo
highlight default link odinNoCheckin Todo
highlight default link odinHack Todo

highlight default link odinTemplate Constant
" Keep odinTagNote as an alias target for existing colorscheme overrides.
highlight default link odinTagNote Identifier
highlight default link odinAttribute odinTagNote
highlight default link odinAttributeName odinAttribute
highlight default link odinAttributeList odinAttribute
highlight default link odinDataType Type
highlight default link odinBool Boolean
highlight default link odinConstant Constant
highlight default link odinCompilerConstant Special
highlight default link odinNull Constant
highlight default link odinInteger Number
highlight default link odinFloat Float
highlight default link odinHexFloat Float
highlight default link odinImaginary Number
highlight default link odinHex Number
highlight default link odinOct Number
highlight default link odinBin Number
highlight default link odinDoz Number

highlight default link odinAsmInstruction Keyword
highlight default link odinAsmRegister Identifier
highlight default link odinAsmLabel Label
highlight default link odinAsmDelimiter Operator

let b:current_syntax = "odin"

function! s:ExtractImportedPackages(lines) abort
  let l:seen = {}
  let l:pat = '^\s*\%(@\%(([^)]*)\|\h\w*\)\s*\)*\%(using\s\+\)\=import\s\+\%(\(\h\w*\)\s\+\)\=\%("\([^"]*\)"\|`\([^`]*\)`\)'
  for l:line in a:lines
    if l:line !~# '\<import\>'
      continue
    endif
    let l:m = matchlist(l:line, l:pat)
    if empty(l:m)
      continue
    endif
    if !empty(l:m[1])
      let l:name = l:m[1]
    else
      let l:path = !empty(l:m[2]) ? l:m[2] : l:m[3]
      let l:path = substitute(l:path, '/\+$', '', '')
      let l:name = matchstr(l:path, '[^:/]\+$')
    endif
    if !empty(l:name) && l:name !=# '_' && l:name =~# '^\h\w*$'
      let l:seen[l:name] = 1
    endif
  endfor
  return sort(keys(l:seen))
endfunction

function! s:ExtractDeclaredTypes(lines) abort
  let l:seen = {}
  let l:pat = '^\s*\%(@\%(([^)]*)\|\h\w*\)\s*\)*\(\h\w*\)\s*::\s*\%(\%(struct\|enum\|union\|bit_field\|bit_set\|matrix\|distinct\|#type\)\>\|map\s*\[\|\^\)'
  for l:line in a:lines
    if stridx(l:line, '::') < 0
      continue
    endif
    let l:m = matchlist(l:line, l:pat)
    if empty(l:m)
      continue
    endif
    let l:name = l:m[1]
    if !empty(l:name) && l:name !=# '_'
      let l:seen[l:name] = 1
    endif
  endfor
  return sort(keys(l:seen))
endfunction

function! s:RefreshBufferSyntax(force) abort
  if get(b:, 'current_syntax', '') !=# 'odin'
    return
  endif

  let l:lines = getline(1, '$')

  let l:types = s:ExtractDeclaredTypes(l:lines)
  if a:force || l:types !=# get(b:, 'odin_declared_types', [])
    silent! syntax clear odinDeclaredType
    let b:odin_declared_types = l:types
    if !empty(l:types)
      execute 'syntax match odinDeclaredType "\%(\%(\_^\|[^.]\)\.\s*\|->\)\@<!\<\%(' . join(l:types, '\|') . '\)\>\ze\%(\s*:[:=]\)\@!" display'
    endif
  endif

  let l:packages = s:ExtractImportedPackages(l:lines)
  if a:force || l:packages !=# get(b:, 'odin_imported_packages', [])
    silent! syntax clear odinPackageRef
    let b:odin_imported_packages = l:packages
    if !empty(l:packages)
      execute 'syntax match odinPackageRef "\%(\%(\_^\|[^.]\)\.\s*\|->\)\@<!\<\%(' . join(l:packages, '\|') . '\)\>\ze\s*\.\%(\.\)\@!" nextgroup=odinPackageDot skipwhite display'
    endif
  endif
endfunction

augroup odin_syntax_buffer
  autocmd! * <buffer>
  autocmd TextChanged,InsertLeave,BufWritePost <buffer> call s:RefreshBufferSyntax(0)
augroup END

call s:RefreshBufferSyntax(1)
