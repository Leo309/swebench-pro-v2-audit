Changed packages/runtime-core/src/helpers/renderList.ts: v-for over a reactive array now wraps items with toReactive only when the array is not shallow (isShallow check), so shallowReactive array items are passed through raw (refs are no longer unwrapped / objects no longer made deep-reactive).
Iteration tracking via shallowReadArray is unchanged for both deep and shallow arrays.
Added a regression test in packages/runtime-core/__tests__/helpers/renderList.spec.ts (reactive -> items reactive, shallowReactive -> items not reactive).
No real ambiguity; shallowReadonly arrays are not isReactive and were already unaffected.
