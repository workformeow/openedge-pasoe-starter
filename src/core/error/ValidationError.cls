/* 422: the request is well-formed JSON but a value breaks a rule */

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.error.ValidationError INHERITS core.error.ApiError:

  CONSTRUCTOR PUBLIC ValidationError(INPUT pcMessage AS CHARACTER):
    SUPER(pcMessage, shared.HttpStatus:UnprocessableEntity).
  END CONSTRUCTOR.

END CLASS.
