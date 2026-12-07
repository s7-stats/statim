# Changelog

## statim (development version)

## statim 0.1.1

- Updates for compatibility with S7 \> 0.2.2.

### Bug Fixes

- [`state_null()`](https://s7-stats.github.io/statim/reference/null-hyp.md)
  now resolves external variables referenced in a hypothesis expression
  (e.g. `MU(x) <= 0.20 * some_var`) using the environment captured by
  [`rlang::enquo()`](https://rlang.r-lib.org/reference/enquo.html)
  instead of
  [`rlang::caller_env()`](https://rlang.r-lib.org/reference/stack.html).
  The latter depended on the exact shape of the call stack and silently
  failed to find the variable whenever
  [`state_null()`](https://s7-stats.github.io/statim/reference/null-hyp.md)
  was invoked from inside a function,
  [`local()`](https://rdrr.io/r/base/eval.html), or a knitr chunk
  (i.e. any vignette render), even though it happened to work when
  called at the top level of an interactive script.

- Fixed compatibility with the latest
  [S7](https://rconsortium.github.io/S7/) release. `get_model_type()`
  assumed that
  [`S7::S7_class()`](https://rconsortium.github.io/S7/reference/S7_class.html)
  returns `NULL` for non-S7 objects, but the latest S7 release
  (\>=0.2.2) returns a class object for them, so passing a formula as
  the model (e.g. `LINEAR_REG(dist ~ speed, cars)`) failed with no
  applicable method for `'@'` applied to an object of class
  `"S7_S3_class"`, thus it causes breakage.

  - It now checks S7::S7_inherits() first, then call
    [`class()`](https://rdrr.io/r/base/class.html) for the `<formula>`
    objects.

- Fixed `R CMD check` failing to load the namespace with
  `undefined exports`: `anova`, `predict` under S7 \>v0.2.2. `anova` and
  `predict` are S7 external generics for
  [`stats::anova()`](https://rdrr.io/r/stats/anova.html) and
  [`stats::predict()`](https://rdrr.io/r/stats/predict.html). S7 v0.2.2
  and above removes them from the namespace at build time once methods
  are registered on them, so exporting them is no longer valid. They are
  no longer exported.
  [`anova()`](https://s7-stats.github.io/statim/reference/anova-mod.md)
  and
  [`predict()`](https://s7-stats.github.io/statim/reference/predict.md)
  still dispatch to the [statim](https://s7-stats.github.io/statim/)
  methods through `{stats}`.

### Minor Improvements

- “Installation” from `README` fixed its consistency

- Small revisions from `vignettes`, improving the quality.

  - Fixing `usage/` (examples) explanations.
  - `statim.Rmd` has clarifications on its comparison to other packages.

## statim 0.1.0

CRAN release: 2026-08-07

- Initial CRAN submission.

- New and much modern approach to statistical inference in R

- Core API built with S7, taking advantage of formal classes and
  constructors.

- Two complementary interfaces:

  1.  Eager Form Approach:

      ``` r
      <<STAT_FN>>(<var_id>, <data>)
      ```

  2.  Piped/Grammar Syntax

      ``` r
      ... |>
          define_model(<data/var_id>, <data/var_id>) |> 
          prepare_*(<<STAT_FN>>) |> 
          state_null(<expr>) |> 
          via("<method>") |> 
          conclude() |> 
          <output-process-fn>()
      ```
