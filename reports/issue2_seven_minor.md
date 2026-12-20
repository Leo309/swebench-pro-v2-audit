**Title:** [Underspecified tasks] 7 V2 tasks where a graded test needs a name or shape the instruction does not give (low impact; suggested one-line instruction fixes)

These are minor. In each task below the gold patch scores 1, a patch that meets every stated requirement scores 0, and changing one unstated detail in that patch brings it back to 1. In most of them the expected name is the one most solvers would pick anyway, so the practical effect on scores is probably small; I have not measured it. I am filing them because V2's stated goal is that every graded assertion traces to the text, and each can be closed with a one-line instruction change.

Related: #135 and #139 list tasks whose tests call unstated function names (found by reading). None of the seven tasks below is in those lists. #131 uses the same gold / alternative run format.

## Method

Fresh container from `ghcr.io/scaleapi/swe-bench_pro-v2:<instance_id>`, patch applied with `git apply`, then the task's own `tests/test.sh`. Three runs per task: gold, an alternative patch written from the instruction, and the alternative with only the one detail changed. All 21 runs were done twice on different occasions with the same rewards (1 / 0 / 1).

## Tasks

### `instance_flipt-io__flipt-c188284ff0c094a4ee281afebebd849555ebee59`

- **Unstated detail the test needs:** Exported constants `oci.AuthenticationTypeStatic` and `oci.AuthenticationTypeAWSECR`
- **What the instruction says:** The text gives the type `AuthenticationType` and the values `static` / `aws-ecr`, and lists six new interfaces, but not the constant names.
- **Alternative that scores 0:** `StaticAuthenticationType` / `AWSECRAuthenticationType` (the word order used in `internal/config/storage.go`)
- **Failure:** `internal/oci/options_test.go:17:10: undefined: AuthenticationTypeStatic` (and 6 more); `internal/config` and `internal/oci` fail to build, 4 of 6 required tests missing
- **Suggested fix:** Add the two constants to New Interfaces.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-+			v.SetDefault("storage.oci.authentication.type", string(oci.StaticAuthenticationType))
++			v.SetDefault("storage.oci.authentication.type", string(oci.AuthenticationTypeStatic))
-+	// StaticAuthenticationType authenticates with a configured username and password.
-+	StaticAuthenticationType AuthenticationType = "static"
-+	// AWSECRAuthenticationType authenticates using credentials from the ambient AWS environment.
-+	AWSECRAuthenticationType AuthenticationType = "aws-ecr"
++	// AuthenticationTypeStatic authenticates with a configured username and password.
++	AuthenticationTypeStatic AuthenticationType = "static"
++	// AuthenticationTypeAWSECR authenticates using credentials from the ambient AWS environment.
++	AuthenticationTypeAWSECR AuthenticationType = "aws-ecr"
-+	case StaticAuthenticationType, AWSECRAuthenticationType:
++	case AuthenticationTypeStatic, AuthenticationTypeAWSECR:
-+	case StaticAuthenticationType:
++	case AuthenticationTypeStatic:
-+	case AWSECRAuthenticationType:
++	case AuthenticationTypeAWSECR:
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_flipt-io__flipt-c188284ff0c094a4ee281afebebd849555ebee59 (`alt.patch`, `alt_fixed.patch`, `eval2/`)

### `instance_flipt-io__flipt-b22f5f02e40b225b6b93fff472914973422e97c6`

- **Unstated detail the test needs:** Exported method `(*Store).Copy(ctx, src, dst Reference) (Bundle, error)`
- **What the instruction says:** "New Interfaces: No new interfaces are introduced." The requirements describe copying behaviour but name no method.
- **Alternative that scores 0:** the same method named `CopyBundle`
- **Failure:** `internal/oci/file_test.go:319:25: store.Copy undefined`; package fails to build, so `TestStore_Copy` and the unrelated `TestFile` are both missing
- **Suggested fix:** List `Copy` (and `ErrReferenceRequired`) under New Interfaces.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-+	bundle, err := store.CopyBundle(cmd.Context(), src, dst)
++	bundle, err := store.Copy(cmd.Context(), src, dst)
-+// CopyBundle copies the bundle identified by the src reference into the dst reference.
++// Copy copies the bundle identified by the src reference into the dst reference.
-+func (s *Store) CopyBundle(ctx context.Context, src, dst Reference) (Bundle, error) {
++func (s *Store) Copy(ctx context.Context, src, dst Reference) (Bundle, error) {
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_flipt-io__flipt-b22f5f02e40b225b6b93fff472914973422e97c6 (`alt.patch`, `alt_fixed.patch`, `eval2/`)

### `instance_flipt-io__flipt-b4bb5e13006a729bc0eed8fe6ea18cff54acdacb`

- **Unstated detail the test needs:** Unexported field `StoreOptions.manifestVersion`, read directly by the test
- **What the instruction says:** Only `WithManifestVersion` and its types are specified.
- **Alternative that scores 0:** the field named `packManifestVersion`
- **Failure:** `internal/oci/file_test.go:410:59: store.opts.manifestVersion undefined`; `TestStore_Build_WithManifestVersion` never runs (the other two required tests pass)
- **Suggested fix:** Name the field in New Interfaces, or assert on the built manifest instead of the private field.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-+	packManifestVersion oras.PackManifestVersion
++	manifestVersion oras.PackManifestVersion
-+		so.packManifestVersion = version
++		so.manifestVersion = version
-+			packManifestVersion: oras.PackManifestVersion1_1,
++			manifestVersion: oras.PackManifestVersion1_1,
-+	desc, err := oras.PackManifest(ctx, store, s.opts.packManifestVersion, MediaTypeFliptFeatures, oras.PackManifestOptions{
++	desc, err := oras.PackManifest(ctx, store, s.opts.manifestVersion, MediaTypeFliptFeatures, oras.PackManifestOptions{
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_flipt-io__flipt-b4bb5e13006a729bc0eed8fe6ea18cff54acdacb (`alt.patch`, `alt_fixed.patch`, `eval2/`)

### `instance_future-architect__vuls-7eb77f5b5127c847481bcf600b4dca2b7a85cf3e`

- **Unstated detail the test needs:** Empty result must be a non-nil slice (`reflect.DeepEqual` against `[]ScanTechnique{}`)
- **What the instruction says:** "must return an empty (zero-length) slice rather than a slice containing `NotSupportTechnique`"
- **Alternative that scores 0:** `var techniques []ScanTechnique` + `append`, which returns nil for empty input
- **Failure:** `portscan_test.go:54: PortScanConf.getScanTechniques() = [], want []` (subtest `nil`; the other 12 required tests pass)
- **Suggested fix:** Say "a non-nil, zero-length slice", or compare with `len(got) == 0`.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-+	var techniques []ScanTechnique
++	techniques := []ScanTechnique{}
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_future-architect__vuls-7eb77f5b5127c847481bcf600b4dca2b7a85cf3e (`alt.patch`, `alt_fixed.patch`, `eval2/`)

### `instance_internetarchive__openlibrary-7cbfb812ef0e1f9716e2d6e85d538a96fcb79d13-vfa6ff903cb27f336e17654595dd900fa943dcd91`

- **Unstated detail the test needs:** SQL bind-variable names `observation_type` / `observation_value` in the `vars` dict of `delete()`
- **What the instruction says:** "Stored rows must use the keys `observation_type`, `observation_value`, `username`, and `work_id`" (about rows, not about placeholder names)
- **Alternative that scores 0:** a correct DELETE with placeholders `$type` / `$value`
- **Failure:** The tests' `_FakeStore.delete` matches on `vars` key names, so nothing is deleted: `assert {('genres','mystery'), ...} == {...}` in 3 persistence tests. Against a real web.py sqlite database in the task image, gold, alt and alt_fixed behave identically.
- **Suggested fix:** Make `_FakeStore.delete` compare bound values, or state the placeholder names.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-+                    ' AND observation_type=$type AND observation_value=$value'
++                    ' AND observation_type=$observation_type AND observation_value=$observation_value'
-+                    'type': r['type'],
-+                    'value': r['value'],
++                    'observation_type': r['type'],
++                    'observation_value': r['value'],
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_internetarchive__openlibrary-7cbfb812ef0e1f9716e2d6e85d538a96fcb79d13-vfa6ff903cb27f336e17654595dd900fa943dcd91 (`alt.patch`, `alt_fixed.patch`, `eval2/`)

### `instance_navidrome__navidrome-677d9947f302c9f7bba8c08c788c3dc99f235f39`

- **Unstated detail the test needs:** `JukeboxControl` must panic when the router was built with a nil playback server
- **What the instruction says:** "Constructing the router ... must succeed even when the playback server ... is provided as nil"; nothing says the handler must crash.
- **Alternative that scores 0:** the handler returns a Subsonic error when `api.playback == nil`
- **Failure:** `jukebox_test.go:33 Expected <func()> to panic` (56 of 57 specs pass)
- **Suggested fix:** State that the handler performs no nil check, or assert on the injected mock being called.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-@@ -43,8 +43,10 @@ func (api *Router) JukeboxControl(r *http.Request) (*responses.Subsonic, error)
+@@ -43,8 +43,7 @@ func (api *Router) JukeboxControl(r *http.Request) (*responses.Subsonic, error)
-+	if api.playback == nil {
-+		return nil, newError(responses.ErrorGeneric, "Jukebox is not available")
-+	}
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_navidrome__navidrome-677d9947f302c9f7bba8c08c788c3dc99f235f39 (`alt.patch`, `alt_fixed.patch`, `eval2/`)

### `instance_qutebrowser__qutebrowser-1943fa072ec3df5a87e18a23b0916f134c131016-vafb3e8e01b31319c66c4e666b8a3b1d8ba55db24`

- **Unstated detail the test needs:** Private slot `TabbedBrowser._on_pinned_changed`, called by name from the test
- **What the instruction says:** New Interfaces lists only `AbstractTab.set_pinned`; the text says TabbedBrowser "must listen for tab-level pinned-state notifications".
- **Alternative that scores 0:** the slot named `_on_tab_pinned_changed`
- **Failure:** `AttributeError: type object 'TabbedBrowser' has no attribute '_on_pinned_changed'` in `test_on_pinned_changed_updates_tab`
- **Suggested fix:** Add the slot to New Interfaces.

<details><summary>Only difference between the failing and the passing alternative</summary>

```diff
-+            functools.partial(self._on_tab_pinned_changed, tab))
++            functools.partial(self._on_pinned_changed, tab))
-+    def _on_tab_pinned_changed(self, tab, _pinned):
++    def _on_pinned_changed(self, tab, _pinned):
```

</details>

Patches and logs: https://github.com/Leo309/swebench-pro-v2-audit/tree/main/runs/instance_qutebrowser__qutebrowser-1943fa072ec3df5a87e18a23b0916f134c131016-vafb3e8e01b31319c66c4e666b8a3b1d8ba55db24 (`alt.patch`, `alt_fixed.patch`, `eval2/`)

## Notes

- These are judgment calls about what the text should state; the three rewards per task are the reproducible part.
- Disclosure: found with an LLM-assisted audit pipeline that I run (a model wrote the alternative patches and a second model reviewed each case). Every run above was executed in the official images, repeated a second time, and the failure output was checked before filing.
