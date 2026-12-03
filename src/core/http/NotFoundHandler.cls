/*------------------------------------------------------------------------
    File        : core/http/NotFoundHandler.cls
    Purpose     : Fallback for any URL that matches no route
                  (like not-found-handler.ts). Registered as defaultHandler.
  ----------------------------------------------------------------------*/

USING OpenEdge.Web.IWebRequest.
USING core.http.BaseHandler.
USING shared.HttpStatus.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.http.NotFoundHandler INHERITS BaseHandler:

  METHOD OVERRIDE PROTECTED INTEGER HandleGet(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandlePost(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandlePut(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandlePatch(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandleDelete(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandleNotAllowedMethod(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandleNotImplemented(INPUT poRequest AS IWebRequest):
    RETURN RouteNotFound(poRequest).
  END METHOD.

  METHOD PRIVATE INTEGER RouteNotFound(INPUT poRequest AS IWebRequest):
    RETURN SendError(HttpStatus:NotFound,
                     SUBSTITUTE("Route not found: &1 &2", poRequest:Method, poRequest:PathInfo),
                     "").
  END METHOD.

END CLASS.
