/*------------------------------------------------------------------------
    File        : core/error/ApiError.cls
    Purpose     : An error the client may see (like AppError in the Node starter).
                  Its message, StatusCode and ErrorCode go into the response.
                  Anything thrown that is NOT an ApiError becomes a generic 500
                  in BaseHandler, so internal messages never reach the client.

    Note        : Named ApiError (not AppError) because Progress.Lang.AppError
                  is always in scope and the short name would be ambiguous.
  ----------------------------------------------------------------------*/

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.error.ApiError INHERITS Progress.Lang.AppError:

  DEFINE PUBLIC PROPERTY StatusCode AS INTEGER   NO-UNDO GET. PRIVATE SET.

  /* Machine-readable reason the client can switch on, e.g. "TOKEN_EXPIRED" */
  DEFINE PUBLIC PROPERTY ErrorCode  AS CHARACTER NO-UNDO GET. PRIVATE SET.

  CONSTRUCTOR PUBLIC ApiError(INPUT pcMessage AS CHARACTER, INPUT piStatusCode AS INTEGER):
    SUPER(pcMessage, 0).
    StatusCode = piStatusCode.
  END CONSTRUCTOR.

  /* e.g. UNDO, THROW (NEW ApiError("Token expired", 401)):WithCode("TOKEN_EXPIRED"). */
  METHOD PUBLIC core.error.ApiError WithCode(INPUT pcCode AS CHARACTER):
    ErrorCode = pcCode.
    RETURN THIS-OBJECT.
  END METHOD.

END CLASS.
