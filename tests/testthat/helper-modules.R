# The package's modules: every X with XInputsUI, XOutputUI, XServer and XApp
# all exported. Derived from the exports so it cannot drift from the package.
.exported_modules <- function() {
    exports <- getNamespaceExports("sciVizModules")
    stems <- sub("InputsUI$", "", grep("InputsUI$", exports, value = TRUE))
    sort(stems[vapply(stems, function(s) {
        all(paste0(s, c("OutputUI", "Server", "App")) %in% exports)
    }, logical(1))])
}
