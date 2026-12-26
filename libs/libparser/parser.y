%code requires {
    #include "libcomp/libcomp.h"
    #include "libcomp/parsevals.h"
}

%{
#include <stdio.h>
#include <stdlib.h>
#include <cstdio>
#include <string>
#include "libcomp/libcomp.h"
#include "libcomp/util.h"
#include "libcomp/typecheck.h"
#include "liblexer/lexer.h"

int yylex();
void yyerror(const char *s);

%}

%locations

%define parse.error detailed 

%code {
    using namespace libcomp;
    using namespace util;
    using namespace typecheck;
}

%union {
    int ival;
    char* sval;
    libcomp::Exp exp;
    libcomp::StmList* stml;
    libcomp::Stm stm;
    typecheck::Type* typ;
    util::NameType* ntype;
    std::vector<util::NameType>* params;
    libcomp::FnCallParam* fnparam;
    std::vector<libcomp::FnCallParam>* fnparams;
}

/* zou nice zijn om da gwn te importen van tokens.h ma idk of da gaat */
%token INTEGER    258
%token IDENTIFIER 259
%token PLUS       260
%token MINUS      261
%token MUL        262
%token DIV        263
%token LT         264
%token GT         265
%token LE         266
%token GE         267
%token AND        268
%token OR         269
%token NOT        270
%token EQ         271
%token NEQ        272
%token VAR        273
%token LET        274
%token ASSIGN     275
%token SEMICOLON  276
%token NEWLINE    277
%token LPAREN     278
%token RPAREN     279
%token LBRACE     280
%token RBRACE     281
%token PRINT      282
%token TRUE       283
%token FALSE      284
%token IF         285
%token ELSE       286
%token WHILE      287
%token COLON      288
%token COMMA      289
%token ARROW      290
%token FUNC       291
%token INTTYPE    292
%token BOOLTYPE   293
%token RETURN     294
%token DO         295
%token ULABEL     296
%token REPEAT     297
%token BREAK      298
%token STRTYPE    299
%token STRLIT     300
%token LEXERR     301

%left OR
%left AND
%nonassoc EQ NEQ LT GT LE GE    /* "1 < 2 < 3" voorkomen */
%left PLUS MINUS
%left MUL DIV

%right UMINUS

%type <ival> INTEGER
%type <sval> IDENTIFIER STRLIT
%type <typ> littype

%type <ntype>  param
%type <params> params paramlist
%type <stm>    fundef

%type <fnparam> callparam
%type <fnparams> callparams callparamlist
%type <exp> funcall
%type <stm> returnstm

%type <exp> boollit valueexpr
%type <stml> program stmts
%type <stm> line
%type <stm> declarestm assignstm
%type <stm> block ifstm whilestm breakstm



/* ---- */
%%

program:
       stmts { result = $$; }




block:
     LBRACE stmts RBRACE { $$ = new BlockStm($2); }

stmts:
      /* leeg programma */   { $$ = new StmList(); }
    | stmts line {
        if ($2 != nullptr) $1->add($2);
        $$ = $1;
    }
    ;


line:
    endline { $$ = nullptr; }
    | valueexpr endline { $$ = new ExpStm($1); }
    | declarestm endline
    | assignstm endline 
    | DO block endline { $$ = new DoBlockStm($2); }
    | ifstm endline 
    | fundef endline
    | returnstm endline
    | whilestm endline
    | breakstm endline
    ;
endline:
    NEWLINE 
    | SEMICOLON
    ;



fundef:
    FUNC IDENTIFIER LPAREN params RPAREN block
        { $$ = new FunDeclare($2, *$4, $6, Type::Void()); free($2); delete $4; }
    | FUNC IDENTIFIER LPAREN params RPAREN ARROW littype block
        { $$ = new FunDeclare($2, *$4, $8, *$7); free($2); delete $4; delete $7; }
    ;
params:
    /* geen parameters */   { $$ = new std::vector<NameType>(); }
    | paramlist
    ;
paramlist:
    param                   { $$ = new std::vector<NameType>(); $$->push_back(*$1); delete $1; }
    | paramlist COMMA param { $1->push_back(*$3); delete $3; $$ = $1; }
    ;
param:
    IDENTIFIER COLON littype { $$ = new NameType($1, $1, $3->kind); free($1); delete $3; }
    | IDENTIFIER IDENTIFIER COLON littype { $$ = new NameType($1, $2, $4->kind); free($1); free($2); delete $4; }
    | ULABEL IDENTIFIER COLON littype { $$ = new NameType("_", $2, $4->kind); free($2); delete $4; }
    ;




funcall:
    /* FunCall(str name, std::vector<FnCallParam> params) : name(name), params(params) {} */
    IDENTIFIER LPAREN callparams RPAREN { $$ = new FunCall($1, *$3); free $1; delete $3;}
    ;
callparams:
    /* geen parameters */   { $$ = new std::vector<FnCallParam>(); }
    | callparamlist
    ;

callparamlist:
    callparam                   { $$ = new std::vector<FnCallParam>(); $$->push_back(*$1); delete $1; }
    | callparamlist COMMA callparam { $1->push_back(*$3); delete $3; $$ = $1; }
    ;
callparam:
    IDENTIFIER COLON valueexpr { $$ = new FnCallParam($1, $3); free($1); }
    | valueexpr { $$ = new FnCallParam("_", $1); }
    ;


whilestm:
    WHILE valueexpr block { $$ = new WhileStm($2, $3, false); }
    | REPEAT block WHILE valueexpr  { $$ = new WhileStm($4, $2, true); }
    ;

ifstm: 
    IF valueexpr block { $$ = new IfStm($2, $3); } 
    | IF valueexpr block ELSE block { $$ = new IfStm($2, $3, $5); } 
    | IF valueexpr block ELSE ifstm { $$ = new IfStm($2, $3, $5); } 
    ;

declarestm:
    LET IDENTIFIER ASSIGN valueexpr { $$ = new DeclareStm($2, $4, false); free($2); }
    | LET IDENTIFIER COLON littype ASSIGN valueexpr { $$ = new DeclareStm($2, $6, false, $4); free($2); delete $4; }
    | VAR IDENTIFIER ASSIGN valueexpr { $$ = new DeclareStm($2, $4, true); free($2); }
    | VAR IDENTIFIER COLON littype ASSIGN valueexpr { $$ = new DeclareStm($2, $6, true, $4); free($2); delete $4; }
    ;

assignstm:
    IDENTIFIER ASSIGN valueexpr { $$ = new AssignStm($1, $3); free($1); }
    ;
returnstm:
    RETURN valueexpr { $$ = new ReturnStm($2); }
    ;
breakstm:
    BREAK { $$ = new BreakStm(); }
    ;


valueexpr:
      INTEGER                       { $$ = new NumExp($1); }
    | STRLIT                        { $$ = new StringExp($1); free($1); }
    | boollit
    | funcall
    | IDENTIFIER                    { $$ = new VariableExp($1); free($1); }
    | MINUS INTEGER %prec UMINUS    { $$ = new NumExp(-$2); }
    | LPAREN valueexpr RPAREN       { $$ = new ParenExp($2); }
    | valueexpr PLUS valueexpr      { $$ = new OpExp($1, Plus, $3); }
    | valueexpr MINUS valueexpr     { $$ = new OpExp($1, Minus, $3); }
    | valueexpr MUL valueexpr       { $$ = new OpExp($1, Multiply, $3); }
    | valueexpr DIV valueexpr       { $$ = new OpExp($1, Divide, $3); }
    | valueexpr AND valueexpr       { $$ = new BoolExp($1, And, $3); }
    | valueexpr OR valueexpr        { $$ = new BoolExp($1, Or, $3); }
    | valueexpr GT valueexpr        { $$ = new BoolExp($1, Gt, $3); }
    | valueexpr LT valueexpr        { $$ = new BoolExp($1, Lt, $3); }
    | valueexpr GE valueexpr        { $$ = new BoolExp($1, Ge, $3); }
    | valueexpr LE valueexpr        { $$ = new BoolExp($1, Le, $3); }
    | valueexpr EQ valueexpr        { $$ = new BoolExp($1, Eq, $3); }
    | valueexpr NEQ valueexpr       { $$ = new BoolExp($1, Neq, $3); }
    ;

boollit:
      TRUE    { $$ = new TFExp(true);  }
    | FALSE   { $$ = new TFExp(false); }
    ;


littype:
    INTTYPE {$$ = new Type(Type::Int()); }
    | BOOLTYPE {$$ = new Type(Type::Bool()); }
    | STRTYPE { $$ = new Type(Type::String()); }
    ;



/*  ---- */
%%

void yyerror(const char *s) {
    // fprintf(stderr, "parse error: %s\n", s);
    fprintf(stderr,"Parse error | line: %d, %d\n%s\n",yylloc.first_line, yylloc.first_column, s);
    exit(1);
}
