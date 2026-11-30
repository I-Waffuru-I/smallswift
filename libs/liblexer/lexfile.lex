%{

  #include "parser.tab.hh"

  /* Keep track of current position of lex for error messages, i.e. 
   * the position just *after* the last token read */
  int line_nr = 1;
  int col_nr = 1; 

#define YY_USER_ACTION \
  yylloc.first_line = yylloc.last_line = line_nr; \
  yylloc.first_column = col_nr; \
  col_nr += yyleng; \
  yylloc.last_column = col_nr;

%}

digit [0-9]
letter [a-zA-Z]
letdig ({digit}|{letter})
identifier {letter}({letdig})*


  /* --- */
%%

\/\/.*(\n\r|\n|\r\n|\r) { line_nr++; col_nr = 1; return (NEWLINE); }
\/\*(.*(\n\r|\n|\r\n|\r))*\*\/ { line_nr++; col_nr = 1; return (NEWLINE); }


\+ { return (PLUS); }
- { return (MINUS); }
\* { return (MUL); }
\/ { return (DIV); }
 
\< { return (LT); }
\> { return (GT); }
\<= { return (LE); }
\>= { return (GE); }
&& { return (AND); }
\|\| { return (OR); }
! { return (NOT); }
== { return (EQ); }
!= { return (NEQ); }
= { return (ASSIGN); }

; { return (SEMICOLON); }
\( { return (LPAREN); }
\) { return (RPAREN); }
\{ { return (LBRACE); }
\} { return (RBRACE); }
: { return (COLON); }
, { return (COMMA); }
-\> { return (ARROW); }

\"[^\"\n]*\" {
    yylval.sval = strndup(yytext + 1, yyleng - 2);
    return (STRLIT);
}

_ { return (ULABEL); }

Int { return (INTTYPE); }
Bool { return (BOOLTYPE); }
String { return (STRTYPE); }

true { return (TRUE); }
false { return (FALSE); }

func { return (FUNC); }
if { return (IF); }
else { return (ELSE); }
while { return (WHILE); }
repeat { return (REPEAT); }
var { return (VAR); }
let { return (LET); }
return { return (RETURN); }
break { return (BREAK); }
do { return (DO); }

(\r\n|\r|\n) { line_nr++; col_nr = 1; return (NEWLINE); }
[ \t\v]+ {}

{digit}+ { yylval.ival = atoi(yytext); return (INTEGER); }

 /* yytext wordt overwritten, moet die clonene en free() callen in parser */
{identifier} { yylval.sval = strdup(yytext); return (IDENTIFIER); }


. {
    if (yytext[0] < ' '){ /* non-printable char */
      /*yyerror*/ fprintf(stderr,"illegal character: ^%c",yytext[0] + '@'); 
    }
    else {
      if (yytext[0] > '~') {
        /* non-printable char printed as octal int padded with zeros, eg \012*/
        /*yyerror(*/fprintf(stderr,"illegal character: \\%03o", (int) yytext[0]);
      }
      else {
        /*yyerror(*/fprintf(stderr,"illegal character: %s",yytext);
      }
    }
    /* lex read exactly one char; the illegal one */
    fprintf(stderr," at line %d column %d\n", line_nr, (col_nr-1));
}

  /* --- */
%%

/* Function called by (f)lex when EOF is read. If yywrap returns a
   true (non-zero) (f)lex will terminate and continue otherwise.*/
int yywrap(){
  return (1);
}
