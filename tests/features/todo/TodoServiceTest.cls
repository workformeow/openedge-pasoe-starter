/*------------------------------------------------------------------------
    File        : tests/features/todo/TodoServiceTest.cls
    Purpose     : ABLUnit tests for TodoService. Uses TodoRepositoryMemory,
                  so no database and no PASOE are needed.
  ----------------------------------------------------------------------*/

USING OpenEdge.Core.Assert.
USING Progress.Json.ObjectModel.JsonObject.
USING features.todo.TodoRepositoryMemory.
USING features.todo.TodoService.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoServiceTest:

  DEFINE PRIVATE VARIABLE oService AS TodoService NO-UNDO.

  /* Runs before every test: fresh, empty repository */
  @Setup.
  METHOD PUBLIC VOID SetUp():
    oService = NEW TodoService(NEW TodoRepositoryMemory()).
  END METHOD.

  @Test.
  METHOD PUBLIC VOID CreateTodo_ReturnsNewTodo():
    DEFINE VARIABLE oTodo AS JsonObject NO-UNDO.

    oTodo = oService:CreateTodo("Write docs").

    Assert:Equals("Write docs", oTodo:GetCharacter("title")).
    Assert:IsFalse(oTodo:GetLogical("done")).
    Assert:Equals(36, LENGTH(oTodo:GetCharacter("id"))).
  END METHOD.

  @Test.
  METHOD PUBLIC VOID ListTodos_ReturnsEveryTodo():
    oService:CreateTodo("First").
    oService:CreateTodo("Second").

    Assert:Equals(2, oService:ListTodos():Length).
  END METHOD.

  @Test (expected="core.error.ConflictError").
  METHOD PUBLIC VOID CreateTodo_Throws_WhenTitleExists():
    oService:CreateTodo("Same title").
    oService:CreateTodo("Same title").
  END METHOD.

  @Test (expected="core.error.NotFoundError").
  METHOD PUBLIC VOID GetById_Throws_WhenMissing():
    oService:GetById("00000000-0000-0000-0000-000000000000").
  END METHOD.

  @Test.
  METHOD PUBLIC VOID Toggle_FlipsDone():
    DEFINE VARIABLE cId AS CHARACTER NO-UNDO.

    cId = oService:CreateTodo("Toggle me"):GetCharacter("id").

    Assert:IsTrue(oService:Toggle(cId):GetLogical("done")).
    Assert:IsFalse(oService:Toggle(cId):GetLogical("done")).
  END METHOD.

  @Test.
  METHOD PUBLIC VOID RemoveTodo_DeletesIt():
    DEFINE VARIABLE cId AS CHARACTER NO-UNDO.

    cId = oService:CreateTodo("Delete me"):GetCharacter("id").
    oService:RemoveTodo(cId).

    Assert:Equals(0, oService:ListTodos():Length).
  END METHOD.

  @Test (expected="core.error.NotFoundError").
  METHOD PUBLIC VOID RemoveTodo_Throws_WhenMissing():
    oService:RemoveTodo("00000000-0000-0000-0000-000000000000").
  END METHOD.

END CLASS.
