/*------------------------------------------------------------------------
    File        : features/todo/TodoModule.cls
    Purpose     : Wiring (like features/todo/index.ts). Picks the repository
                  adapter. To run without a database, swap the line below to
                  NEW TodoRepositoryMemory().
  ----------------------------------------------------------------------*/

USING features.todo.TodoRepository.
USING features.todo.TodoService.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoModule FINAL:

  METHOD PUBLIC STATIC TodoService CreateService():
    RETURN NEW TodoService(NEW TodoRepository()).
  END METHOD.

END CLASS.
