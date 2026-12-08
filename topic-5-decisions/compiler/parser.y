/* =========================================================================
 *  TOPIC 5 · Compiling Control Flow — Decisions
 * FILE: parser.y   —   Phase 2 — Syntax analysis
 * -------------------------------------------------------------------------
 * THE PIPELINE, AND WHERE THIS FILE SITS IN IT
 *   scanner -> parser -> ast -> semantic -> tac -> codegen
 *              ^^^^^^  this file
 *
 * WHAT IS NEW IN TOPIC 5
 *   • `if (cond) stmt` and `if (cond) stmt else stmt`
 *   • The dangling-else ambiguity resolved with %nonassoc precedence
 *   • `switch` with `case`, `default` and fall-through
 *   • Logical operators, placed at the BOTTOM of the precedence table
 *
 * WHAT COMES NEXT
 *   Topic 6 adds no new syntax: it measures, documents and hardens what you have.
 *
 * TOPIC 5 STATUS
 *   Complete.  Each Topic 5 addition is explained by the comment beside it.
 * ========================================================================= */

%{
/* PHASE 2 — SYNTAX ANALYSIS
 *
 * The parser answers one question: do these tokens form a legal program?
 * Bison builds an LALR(1) bottom-up parser from the grammar below.  It reads
 * tokens left to right, shifts them onto a stack, and REDUCES whenever the
 * top of the stack matches the right-hand side of a rule.
 *
 * Answering "yes" is not enough, though — the rest of the compiler needs the
 * program's STRUCTURE.  So each rule carries a semantic action in { } that
 * builds one node of the abstract syntax tree.  $1, $2, ... are the values of
 * the symbols on the right-hand side; $$ is the value this rule hands back.
 *
 *      expr '+' expr   { $$ = createBinOp('+', $1, $3); }
 *       │        │                              │   └── right operand
 *       │        └── $3                         └────── left operand
 *       └── $1
 *
 * By the time yyparse() returns, the tree has been built bottom-up beneath us
 * and `root` points at the whole program.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ast.h"

/* External declarations for lexer interface */
extern int yylex();
extern int yyparse();
extern FILE* yyin;
extern int yylineno;  /* Line number from scanner */

void yyerror(const char* s);
ASTNode* root = NULL;
%}

/* SEMANTIC VALUES UNION */
%union {
    int num;
    char* str;
    struct ASTNode* node;
}

/* TOKEN DECLARATIONS */
%token <num> NUM
%token <str> ID
%token INT PRINT
%token RETURN
%token WHILE FOR BREAK
%token LE GE EQ NE
/* Decision keywords and the two-character logical operators (Topic 5).
 * `!` and `:` are single characters, so like '<' they need no %token. */
%token IF ELSE SWITCH CASE DEFAULT
%token AND OR

/* NON-TERMINAL TYPES */
%type <node> program stmt_list stmt decl assign expr print_stmt
%type <node> decl_or_func_list decl_or_func func_def params param_list param
%type <node> return_stmt block func_call arg_list args
%type <node> while_stmt for_stmt for_init for_cond for_update break_stmt
/* Decision non-terminals (Topic 5).  Each builds an ASTNode*. */
%type <node> if_stmt switch_stmt case_list case_clause opt_stmt_list

/* OPERATOR PRECEDENCE AND ASSOCIATIVITY
 * Listed from lowest to highest precedence.
 *
 * DANGLING-ELSE RESOLUTION:
 *   The grammar has an ambiguity: in  if (c) if (c) s  else s
 *   the "else" can bind to either "if".  The standard resolution
 *   is that else binds to the nearest (innermost) if.
 *
 *   We express this by giving the if-without-else rule a lower
 *   precedence (%prec LOWER_THAN_ELSE) than the ELSE token, so
 *   when bison sees ELSE it shifts (attaches it to the inner if)
 *   rather than reducing (closing the outer if first).
 */
/* Dangling else (Topic 5).  LOWER_THAN_ELSE is a pseudo-token: no rule
 * returns it, it only lends its precedence to the if-without-else rule.
 * Because it is listed BEFORE (= lower than) ELSE, when the parser holds
 * "if (c) stmt" and sees ELSE, the token ELSE outranks the rule, so bison
 * SHIFTS the else onto the inner if instead of reducing.  Listed the other
 * way round, the rule would win, the else would bind to the OUTER if, and
 * t5_02_dangling_else would print the wrong value. */
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE
/* Logical operators (Topic 5) sit at the BOTTOM of the expression table:
 * they combine whole comparisons, so  a < b && c < d  must group as
 * (a < b) && (c < d).  OR is listed before AND, so AND binds tighter and
 * a || b && c  parses as  a || (b && c), exactly as in C. */
%left OR
%left AND
%left EQ NE
%left '<' '>' LE GE
%left '+' '-'
%left '*' '/'
%right UMINUS              /* unary minus                            */
%right NOT                 /* logical not (Topic 5): highest, so !x == y is (!x) == y */

%%

/* PROGRAM RULE - Entry point */
program:
    decl_or_func_list {
        root = $1;
    }
    ;

/* Declaration or function list */
decl_or_func_list:
    decl_or_func {
        $$ = $1;
    }
    | decl_or_func_list decl_or_func {
        $$ = createStmtList($1, $2);
    }
    ;

/* Can be either a function definition or a variable declaration */
decl_or_func:
    func_def { $$ = $1; }
    | decl { $$ = $1; }
    ;


/* FUNCTION DEFINITION - int name(params) { body } */
func_def:
    INT ID '(' params ')' block {
        $$ = createFuncDef($2, $4, $6);
        free($2);
    }
    | INT ID '(' ')' block {
        $$ = createFuncDef($2, NULL, $5);
        free($2);
    }
    ;

/* PARAMETERS */
params:
    param_list { $$ = $1; }
    ;

param_list:
    param {
        $$ = $1;
    }
    | param_list ',' param {
        $$ = createParamList($1, $3);
    }
    ;

param:
    INT ID {
        $$ = createParam($2);
        free($2);
    }
    | INT ID '[' ']' {
        $$ = createArrayParam($2);
        free($2);
    }
    ;

/* BLOCK STATEMENT */
block:
    '{' stmt_list '}' {
        $$ = createBlock($2);
    }
    | '{' '}' {
        $$ = createBlock(NULL);
    }
    ;


/* STATEMENT LIST */
stmt_list:
    stmt {
        $$ = $1;
    }
    | stmt_list stmt {
        $$ = createStmtList($1, $2);
    }
    ;

/* STATEMENT TYPES */
stmt:
    decl
    | assign
    | print_stmt
    | return_stmt
    | while_stmt
    | for_stmt
    | break_stmt
    | if_stmt          /* Topic 5 */
    | switch_stmt      /* Topic 5 */
    | block
    | func_call ';' { $$ = $1; }
    ;

/* SWITCH STATEMENT (Topic 5)
 *   switch (expr) { case 1: ... case 2: ... default: ... }
 * The clauses form a linked list through NODE_CASE->next. */
switch_stmt:
    SWITCH '(' expr ')' '{' case_list '}' {
        $$ = createSwitch($3, $6);
    }
    ;

/* CASE LIST — zero or more clauses, kept in SOURCE ORDER.
 * The rule is left-recursive (case_list case_clause), so clauses arrive
 * first to last; each new one is APPENDED at the tail.  Prepending would
 * reverse the list, and fall-through (which runs into the NEXT clause)
 * would then run into the wrong body.  Walking to the tail is O(n) per
 * clause, which is fine for the handful of cases a switch has. */
case_list:
    /* empty */ {
        $$ = NULL;
    }
    | case_list case_clause {
        if (!$1) {
            $$ = $2;                              /* first clause = head */
        } else {
            ASTNode* tail = $1;
            while (tail->data.case_clause.next) tail = tail->data.case_clause.next;
            tail->data.case_clause.next = $2;     /* append at the tail */
            $$ = $1;
        }
    }
    ;

/* CASE CLAUSE — `case N:` or `default:` followed by optional statements.
 * Only non-negative integer constants (NUM) are allowed as labels.
 * The clause is only reduced after the parser has read the token AFTER
 * its body (usually on the next line), so yylineno is late by then.  The
 * mid-rule action { ... } runs right after the keyword and records the
 * keyword's own line ($<num>2), which the semantic errors then report. */
case_clause:
    CASE { $<num>$ = yylineno; } NUM ':' opt_stmt_list {
        $$ = createCase($3, 0, $5);
        $$->lineno = $<num>2;
    }
    | DEFAULT { $<num>$ = yylineno; } ':' opt_stmt_list {
        $$ = createCase(0, 1, $4);
        $$->lineno = $<num>2;
    }
    ;

/* OPTIONAL STATEMENT LIST — an empty body is what lets labels share code:
 *   case 4:            <- empty body, falls through
 *   case 5: print(45); */
opt_stmt_list:
    /* empty */ {
        $$ = NULL;
    }
    | stmt_list {
        $$ = $1;
    }
    ;

/* BREAK STATEMENT — leave the innermost loop or switch early */
break_stmt:
    BREAK ';' {
        $$ = createBreak();
    }
    ;

/* DECLARATION - int x; or int arr[10]; */
decl:
    INT ID ';' {
        $$ = createDecl("int", $2);
        free($2);
    }
    | INT ID '[' NUM ']' ';' {
        $$ = createArrayDecl($2, $4);
        free($2);
    }
    ;

/* ASSIGNMENT - x = expr; or arr[i] = expr; */
assign:
    ID '=' expr ';' {
        $$ = createAssign($1, $3);
        free($1);
    }
    | ID '[' expr ']' '=' expr ';' {
        ASTNode* lhs = createArrayIndex($1, $3);
        $$ = createAssign(NULL, $6);
        $$->data.assign.arrayLHS = lhs;
        free($1);
    }
    ;

/* RETURN STATEMENT */
return_stmt:
    RETURN expr ';' {
        $$ = createReturn($2);
    }
    | RETURN ';' {
        $$ = createReturn(NULL);
    }
    ;

/* IF STATEMENT (Topic 5) — two forms, and the dangling-else problem.
 *
 * In  if (a) if (b) s1 else s2  the parser, holding "if (b) s1" and
 * seeing ELSE, could REDUCE the inner if (else goes to the outer if) or
 * SHIFT the else (else goes to the inner if).  Without %prec bison reports
 * this as a shift/reduce conflict (1 conflict; see README).  %prec
 * LOWER_THAN_ELSE gives the first rule a precedence BELOW the ELSE token,
 * so bison shifts: the else binds to the NEAREST if, as in C, and
 * `bison -v parser.y` reports no conflicts. */
if_stmt:
    IF '(' expr ')' stmt %prec LOWER_THAN_ELSE {
        $$ = createIf($3, $5, NULL);       /* no else: else_stmt is NULL */
    }
    | IF '(' expr ')' stmt ELSE stmt {
        $$ = createIf($3, $5, $7);
    }
    ;

/* WHILE LOOP */
while_stmt:
    WHILE '(' expr ')' stmt {
        $$ = createWhile($3, $5);
    }
    ;

/* FOR LOOP - for (init; condition; update) body
 * All three header parts are optional (may be empty).
 * Syntax: for ( for_init ; for_cond ; for_update ) stmt
 */
for_stmt:
    FOR '(' for_init ';' for_cond ';' for_update ')' stmt {
        $$ = createFor($3, $5, $7, $9);
    }
    ;

/* FOR INIT - optional initialization (assignment without semicolon) */
for_init:
    /* empty - no initialization */  {
        $$ = NULL;
    }
    | ID '=' expr {
        /* Simple scalar assignment: e.g., i = 0 */
        $$ = createAssign($1, $3);
        free($1);
    }
    | ID '[' expr ']' '=' expr {
        /* Array element assignment: e.g., arr[0] = 0 */
        ASTNode* lhs = createArrayIndex($1, $3);
        $$ = createAssign(NULL, $6);
        $$->data.assign.arrayLHS = lhs;
        free($1);
    }
    ;

/* FOR CONDITION - optional loop condition expression */
for_cond:
    /* empty - no condition means loop forever (always true) */ {
        $$ = NULL;
    }
    | expr {
        /* Condition expression: e.g., i < 10 */
        $$ = $1;
    }
    ;

/* FOR UPDATE - optional per-iteration update (assignment without semicolon) */
for_update:
    /* empty - no update step */ {
        $$ = NULL;
    }
    | ID '=' expr {
        /* Simple scalar update: e.g., i = i + 1 */
        $$ = createAssign($1, $3);
        free($1);
    }
    | ID '[' expr ']' '=' expr {
        /* Array element update: e.g., arr[i] = arr[i] + 1 */
        ASTNode* lhs = createArrayIndex($1, $3);
        $$ = createAssign(NULL, $6);
        $$->data.assign.arrayLHS = lhs;
        free($1);
    }
    ;


/* EXPRESSION RULES */
expr:
    NUM {
        $$ = createNum($1);
    }
    | ID {
        $$ = createVar($1);
        free($1);
    }
    | ID '[' expr ']' {
        $$ = createArrayIndex($1, $3);
        free($1);
    }
    | func_call {
        $$ = $1;
    }
    | expr '+' expr {
        $$ = createBinOp('+', $1, $3);
    }
    | expr '-' expr {
        $$ = createBinOp('-', $1, $3);
    }
    | expr '*' expr {
        $$ = createBinOp('*', $1, $3);
    }
    | expr '/' expr {
        $$ = createBinOp('/', $1, $3);
    }
    | expr '<' expr {
        $$ = createBinOp('<', $1, $3);
    }
    | expr '>' expr {
        $$ = createBinOp('>', $1, $3);
    }
    | expr LE expr {
        $$ = createBinOp('l', $1, $3);  /* 'l' for <= */
    }
    | expr GE expr {
        $$ = createBinOp('g', $1, $3);  /* 'g' for >= */
    }
    | expr EQ expr {
        $$ = createBinOp('e', $1, $3);  /* 'e' for == */
    }
    | expr NE expr {
        $$ = createBinOp('n', $1, $3);  /* 'n' for != */
    }
    | '-' expr %prec UMINUS {
        $$ = createBinOp('u', $2, NULL);  /* 'u' for unary minus */
    }
    /* Logical operators (Topic 5).  They reuse NODE_BINOP with one-character
     * codes, like the relational operators above.  Every one yields exactly
     * 0 or 1; the code generator is what guarantees that. */
    | expr AND expr {
        $$ = createBinOp('&', $1, $3);  /* '&' for && */
    }
    | expr OR expr {
        $$ = createBinOp('|', $1, $3);  /* '|' for || */
    }
    | '!' expr %prec NOT {
        $$ = createBinOp('!', $2, NULL);  /* '!' is unary: no right operand, like 'u' */
    }
    | '(' expr ')' {
        $$ = $2;
    }
    ;

/* FUNCTION CALL */
func_call:
    ID '(' args ')' {
        $$ = createFuncCall($1, $3);
        free($1);
    }
    | ID '(' ')' {
        $$ = createFuncCall($1, NULL);
        free($1);
    }
    ;

/* ARGUMENTS */
args:
    arg_list { $$ = $1; }
    ;

arg_list:
    expr {
        $$ = $1;  /* Single argument becomes the arg node */
    }
    | arg_list ',' expr {
        $$ = createArgList($1, $3);
    }
    ;


/* PRINT STATEMENT */
print_stmt:
    PRINT '(' expr ')' ';' {
        $$ = createPrint($3);
    }
    ;

%%

/* ERROR HANDLING */
void yyerror(const char* s) {
    fprintf(stderr, "Syntax Error at line %d: %s\n", yylineno, s);
}
