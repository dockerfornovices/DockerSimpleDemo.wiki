$if(titleblock)$
$titleblock$
$endif$

$if(title)$
<h1>
$title$
</h1>
$endif$

$if(author)$
Author: $author$
$endif$

$if(abstract)$
Abstract:
```
$abstract$
```
$endif$

$for(header-includes)$
$header-includes$

$endfor$
$for(include-before)$
$include-before$

$endfor$
$if(toc)$
$table-of-contents$

$endif$
$body$
$for(include-after)$

$include-after$
$endfor$
