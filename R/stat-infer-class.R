#' Base class for all statistical result objects
#'
#' `class_stat_infer` is the base abstract S7 class for all result objects returned
#' by `fn` in [baseline()] and [variant()]. Concrete result classes like
#' [class_lm_object] inherit from it.
#'
#' Inheriting from `class_stat_infer` is the contract that enables automatic
#' dispatch for [auto_tidy()], and future `auto_plot()` and `auto_export()`
#' generics, without any manual registration via [making_tidy()].
#'
#' @section Protocol:
#' Inheriting from `class_stat_infer` is the contract that enables automatic
#' dispatch for [auto_tidy()], and future `auto_plot()` and `auto_export()`
#' generics, without any manual registration via [making_tidy()].
#'
#' When `fn` in [baseline()] or [variant()] returns a `class_stat_infer`
#' subclass, [tidy()] calls [auto_tidy()] on it automatically. Register a
#' method on your result class to participate:
#'
#' ```r
#' example_out = S7::new_class("example_out", parent = class_stat_infer)
#'
#' S7::method(auto_tidy, example_out) = function(x, ...) {
#'     # return something
#' }
#' ```
#'
#' @section Variant inheritance:
#' A variant whose `fn` returns the same result class as `baseline` inherits
#' all `auto_*()` methods for free via S7's parent chain. A variant that
#' returns a subclass overrides only what it needs — everything else
#' inherits automatically:
#'
#' ```r
#' my_result_boot = S7::new_class("my_result_boot", parent = my_result)
#'
#' # only auto_tidy() differs
#' # all other auto_*() inherited from my_result
#' S7::method(auto_tidy, my_result_boot) = function(x, ...) {
#'     tibble::tibble(...)
#' }
#' ```
#'
#' @section Class hierarchy:
#' The built-in hierarchy is:
#'
#' ```
#' class_stat_infer
#'     |-- anova_able
#'     |       `-- class_lm_object
#'     |-- class_null_infer
#'     |       |-- class_ttest_one
#'     |       |-- class_ttest_two
#'     |       |-- class_corr_two
#'     |       `-- class_p_test
#'     `-- <your-own-output-class>
#'             `-- <your-own-subclass>
#' ```
#'
#' Downstream packages can extend the hierarchy further by using any
#' `class_stat_infer` subclass as a `parent` in `S7::new_class()`.
#'
#' @returns An S7 abstract class generator. `class_stat_infer` cannot be
#' instantiated directly, so calling it raises an error. It exists only as a
#' parent class for the concrete result classes described in the Class
#' hierarchy section above.
#'
#' @seealso [baseline()], [variant()], [auto_tidy()], [class_lm_object]
#'
#' @export
class_stat_infer = S7::new_class("stat_infer", abstract = TRUE)

is_class_stat_infer = function(x) S7::S7_inherits(x, class_stat_infer)

#' Base class for results of tests with a stated null hypothesis
#'
#' `class_null_infer` is an abstract subclass of [class_stat_infer] for tests
#' that support [state_null()]. [class_ttest_one], [class_ttest_two],
#' [class_corr_two], and [class_p_test] inherit from it.
#'
#' The property `null_claim` holds the null hypothesis. [conclude()] sets it to
#' the claim of [state_null()], and it is `NULL` if no claim was stated.
#'
#' Use `class_null_infer` as the `parent` of a result class if the test has a
#' claim parser, see [map_claim()].
#'
#' @usage NULL
#'
#' @returns An S7 abstract class generator. `class_null_infer` cannot be
#' instantiated directly, so calling it raises an error.
#'
#' @seealso [class_stat_infer], [state_null()], [map_claim()]
#'
#' @export
class_null_infer = S7::new_class(
    "null_infer",
    parent = class_stat_infer,
    abstract = TRUE,
    properties = list(
        null_claim = S7::new_property(
            default = NULL,
            validator = function(value) {
                if (!is.null(value) && !S7::S7_inherits(value, null_claim)) {
                    "must be a <null_claim> object or NULL"
                }
            }
        )
    )
)
