# Lua Code Documentation Guide (`references/lua.md`)

## Standard
**LuaLS / LuaCATS (Lua Comment And Type System)** (`---` triple-dash doc comments).

## Mandatory Rules
1. Place `---` (triple-dash) doc comment blocks immediately above module tables, exported/public functions, type definitions (`---@class`, `---@alias`), and non-trivial local helpers with **no blank line** between the doc block and the declaration.
2. Start with a concise one-line summary ending with a period, followed by additional prose only when documenting side effects (buffer/option mutation, I/O, global state) or error conditions.
3. Always provide explicit **LuaCATS** annotations specifying both types and domain semantics:
   - `---@param name type Description and domain constraints.` (Append `?` to the parameter name or use `type?` for optional/nullable parameters, stating the default value.)
   - `---@return type name? Description of the returned value.` (Use one `---@return` line per returned value for multi-return functions; omit for void functions.)
   - `---@class Name` and `---@field name type Description.` for structured tables, option objects, and modules.
   - `---@alias Name type` for union/domain types, and `---@type type` / `---@module 'name'` for typed variables and configuration tables (such as Neovim/plugin specs).
4. Reserve `---` strictly for LuaCATS doc blocks; use `--` (double-dash) for sparse inline implementation comments that explain non-obvious *why* rationale.

## Examples

### English (`lang-en`)
```lua
---@class RetryOptions
---@field max_attempts integer Maximum number of execution attempts (>= 1).
---@field backoff_ms? integer Base delay in milliseconds between retries. Defaults to 100.

--- Execute a protected callback with linear backoff retries.
---
--- Side effects: Sleeps between failed attempts via `vim.wait` when running in Neovim.
---@param fn fun(): any Zero-argument callback to invoke under `pcall`.
---@param opts RetryOptions Retry policy configuration.
---@return boolean ok True if `fn` succeeded within `opts.max_attempts`.
---@return any result Return value of `fn` on success, or the last error message on failure.
function M.with_retry(fn, opts) ... end
```

### Portuguese (`lang-pt`)
```lua
---@class RetryOptions
---@field max_attempts integer Número máximo de tentativas de execução (>= 1).
---@field backoff_ms? integer Atraso base em milissegundos entre tentativas. Padrão é 100.

--- Executa um callback protegido com retentativas e backoff linear.
---
--- Efeitos colaterais: Aguarda entre falhas usando `vim.wait` em ambiente Neovim.
---@param fn fun(): any Callback sem argumentos invocado via `pcall`.
---@param opts RetryOptions Configuração da política de retentativas.
---@return boolean ok Verdadeiro se `fn` concluir dentro de `opts.max_attempts`.
---@return any result Valor retornado por `fn` em caso de sucesso, ou última mensagem de erro na falha.
function M.with_retry(fn, opts) ... end
```
