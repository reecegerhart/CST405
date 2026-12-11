# Contributions

Topic 6: Complete Compiler

The work is split by pipeline stage, as in Topics 3 and 4: Reece owns the front end and Stylianos the back end. Each owner reviews, understands and presents their part. The changes were made with Claude Code (AI assistance).

| Task | Owner |
|---|---|
| Lexical errors stop compilation, with line numbers (`scanner.l`, `main.c`); Windows line endings | Reece |
| Syntax errors name the unexpected token (`parser.y`) | Reece |
| Constant `if` warning (`semantic.c`) and AST printer indentation (`ast.c`) | Reece |
| README: requirements, build and run, worked example, grammar, phases, errors, limitations | Reece |
| Removing starter banners; `.gitignore`; outside-tester build | Reece |
| Unique names for shadowed variables; temporary naming and release (`tac.c`) | Stylianos |
| Copy propagation and register eviction fixes (`tac.c`, `codegen.c`) | Stylianos |
| Jump and label cleanup; `-O0` (`tac.c`, `main.c`) | Stylianos |
| Tests from earlier topics, `make check`, `test-results.txt` | Stylianos |
| Benchmarks, `make bench`, README performance section | Stylianos |
