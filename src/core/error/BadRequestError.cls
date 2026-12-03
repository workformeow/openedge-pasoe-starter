/* 400: the request itself is malformed (e.g. body is not a JSON object) */

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.error.BadRequestError INHERITS core.error.ApiError:

  CONSTRUCTOR PUBLIC BadRequestError(INPUT pcMessage AS CHARACTER):
    SUPER(pcMessage, shared.HttpStatus:BadRequest).
  END CONSTRUCTOR.

END CLASS.
