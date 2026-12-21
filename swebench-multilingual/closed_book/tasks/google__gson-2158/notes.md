Built-in adapters for byte/short/int/long/float/double (TypeAdapters, plus the non-default double/float/long adapters in Gson.java) now convert the Number to their own type on write (byteValue(), shortValue(), ...) instead of emitting Number.toString(); explicit null handling added.
The issue allowed "convert or throw"; I chose standard Java narrowing/widening conversion (no exception), as the least disruptive option, so toJson(1.5, byte.class) gives "1".
Float adapters pass a Float to JsonWriter.value(Number) rather than the newly added value(float), so custom JsonWriter subclasses that don't override it keep working.
Behaviour change to note: toJson(1, double.class) now yields "1.0" rather than "1". Added testNumericConversionOnSerialization to PrimitiveTest.
Surefire is unavailable offline, so tests were run with javac + JUnitCore in /tmp (1166 run; the 5 failures are environment-only: OSGi manifest, obfuscation, illegal-access flag, a non-test class).
