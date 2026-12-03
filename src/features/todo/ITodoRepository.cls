/*------------------------------------------------------------------------
    File        : features/todo/ITodoRepository.cls
    Purpose     : The port. TodoService depends only on this interface,
                  so swapping storage = one new adapter class + one line
                  in TodoModule.

    Adapters    : TodoRepository        (OpenEdge DB, table Todo)
                  TodoRepositoryMemory  (temp-table, used by tests)

    Find* methods return an unknown (?) object when nothing matches.
  ----------------------------------------------------------------------*/

USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonObject.

INTERFACE features.todo.ITodoRepository:

  METHOD PUBLIC JsonArray  FindAll().
  METHOD PUBLIC JsonObject FindById(INPUT pcId AS CHARACTER).
  METHOD PUBLIC JsonObject FindByTitle(INPUT pcTitle AS CHARACTER).
  METHOD PUBLIC JsonObject AddTodo(INPUT pcTitle AS CHARACTER).
  METHOD PUBLIC JsonObject SetDone(INPUT pcId AS CHARACTER, INPUT plDone AS LOGICAL).
  METHOD PUBLIC LOGICAL    RemoveById(INPUT pcId AS CHARACTER).

END INTERFACE.
