# 基础测试 - 确保包可以加载
  test_that("MTaP包可以加载", {
    # 静默加载，避免警告
    suppressPackageStartupMessages(library(MTaP))
    expect_true("MTaP" %in% .packages())
  })
  
  test_that("主要导出函数存在", {
    exports <- getNamespaceExports("MTaP")
    expect_true(length(exports) > 0)
    # 可以检查特定函数
    # expect_true("mtap_aggregate" %in% exports)
  })
