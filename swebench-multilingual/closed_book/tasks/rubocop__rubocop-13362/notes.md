Changed FrozenStringLiteral#uninterpolated_string? (lib/rubocop/cop/mixin/frozen_string_literal.rb) so a dstr containing brace-less interpolation (ivar, cvar, gvar, nth_ref, back_ref children, e.g. "#@foo", "#$1") counts as interpolated, not only `#{...}` (begin).
This stops Style/RedundantFreeze flagging `"#@a/#@b".freeze` on Ruby >= 3.0; the shared helper also corrects Style/MutableConstant and Style/RedundantInterpolationUnfreeze for the same strings.
Added spec cases to spec/rubocop/cop/style/redundant_freeze_spec.rb; the three related cop specs pass and rubocop is clean on the changed files.
No changelog entry added: I did not know the issue number or a contributor handle and did not want to invent them.
Ambiguity: the issue only names RedundantFreeze and ivars; I fixed the shared mixin and covered all brace-less variable forms since the runtime behaviour is the same.
