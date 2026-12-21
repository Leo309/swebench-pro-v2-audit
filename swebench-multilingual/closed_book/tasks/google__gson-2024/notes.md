Added enum constant FieldNamingPolicy.UPPER_CASE_WITH_UNDERSCORES (separateCamelCase with '_' then toUpperCase(Locale.ENGLISH)), mirroring LOWER_CASE_WITH_UNDERSCORES; Javadoc with examples and @since 2.9.0.
Tests: added the policy to the locale-independence upper-casing test and a serialization test in functional/FieldNamingTest.
Ambiguity: placement in the enum (issue is silent) - put it just before LOWER_CASE_WITH_UNDERSCORES, which shifts ordinals of the later constants; acronyms split per letter (aURL -> A_U_R_L) for consistency with the lower-case policy.
Verification: surefire's JUnit provider is missing offline, so the three naming test classes were run directly with JUnitCore (26 tests OK); the full suite was not run.
/testbed/gson/target pre-existed (git-ignored) and was left in place; classes in it were recompiled.
