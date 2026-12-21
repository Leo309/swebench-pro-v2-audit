Cause: Calculation::processTokenStack() builds a "Pruned branch ..." string by concatenating the token; for structured references the token is a StructuredReference object, so nested IFs with table references threw "could not be converted to string".
Fix: use the operand's value() (via the Operand interface) for that message text in both pruning paths (onlyIf / onlyIfNot) in src/PhpSpreadsheet/Calculation/Calculation.php.
Added regression test tests/PhpSpreadsheetTests/Calculation/Engine/StructuredReferenceBranchPruningTest.php (fails before, passes after).
Calculation test suite passes except 3 WebServiceTest mock errors that are unrelated to this change.
Ambiguity: none really; the issue's spreadsheet was not available, so I reproduced with an equivalent nested-IF table formula.
