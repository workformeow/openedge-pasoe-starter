/*------------------------------------------------------------------------
    File        : features/todo/TodoToggleHandler.cls
    Route       : PATCH /todos/{id}/toggle
    Purpose     : Separate handler class because PASOE routes by URL
                  template, one class per template is the simplest mapping.
  ----------------------------------------------------------------------*/

USING OpenEdge.Web.IWebRequest.
USING core.http.BaseHandler.
USING features.todo.TodoModule.
USING features.todo.TodoService.
USING shared.HttpStatus.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoToggleHandler INHERITS BaseHandler:

  DEFINE PRIVATE VARIABLE oService AS TodoService NO-UNDO.

  CONSTRUCTOR PUBLIC TodoToggleHandler():
    oService = TodoModule:CreateService().
  END CONSTRUCTOR.

  METHOD OVERRIDE PROTECTED INTEGER HandlePatch(INPUT poRequest AS IWebRequest):
    RETURN SendSuccess(HttpStatus:Success, "Todo toggled",
                       oService:Toggle(GetUuidParam(poRequest, "id"))).
  END METHOD.

END CLASS.
