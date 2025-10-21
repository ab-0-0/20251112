# 載入套件
library(tidyverse)
library(patchwork)

# 隨機種子與樣本大小設定
set.seed(2025)
n <- 500
xrange <- c(-3, 3)
bin_w <- 0.2

# 建立五種分布的數據框
df <- data.frame(
    type = rep(c("常態分布", "左偏分布", "右偏分布", "高峰分布", "低峰分布"), each = n),
    value = c(
        rnorm(n, mean = 0, sd = 1),       # 常態（normal）
        -rexp(n, rate = 1) + 1,           # 左偏（left-skewed）
        rexp(n, rate = 1) - 1,            # 右偏（right-skewed）
        rt(n, df = 2),                    # 高峰厚尾（leptokurtic）
        runif(n, min = -3, max = 3)       # 低峰（platykurtic）
    )
)

# 建構函式：給定想要的類別順序，回傳「左側 hist + 右側 QQ」的組合圖
make_hist_qq <- function(dat, levels_vec, main_title_hist = NULL, main_title_qq = NULL) {
    dat <- dat |>
        filter(type %in% levels_vec) |>
        mutate(type = base::factor(type, levels = levels_vec))

    p_hist <- ggplot(dat, aes(x = value)) +
        geom_histogram(binwidth = bin_w, fill = "skyblue", color = "white", boundary = 0) +
        facet_wrap(~ type, ncol = 1, scales = "fixed") +
        coord_cartesian(xlim = xrange) +
        labs(x = "數值", y = "頻率", title = main_title_hist) +
        theme_minimal(base_size = 13) +
        theme(
            strip.text = ggplot2::element_text(size = 12, face = "bold"),
            plot.title = ggplot2::element_text(hjust = 0.5)
        )

    p_qq <- ggplot(dat, aes(sample = value)) +
        stat_qq(color = "steelblue") +
        stat_qq_line(color = "red") +
        facet_wrap(~ type, ncol = 1, scales = "free_y") +
        labs(x = "理論常態分位數", y = "樣本分位數", title = main_title_qq) +
        theme_minimal(base_size = 13) +
        theme(
            strip.text = ggplot2::element_text(size = 12, face = "bold"),
            plot.title = ggplot2::element_text(hjust = 0.5)
        )

    p_hist | p_qq
}

# qq_1：常態分布（單一面板），左側 hist、右側 QQ
qq_1 <- make_hist_qq(
    dat = df,
    levels_vec = c("常態分布"),
    main_title_hist = "常態分布的直方圖",
    main_title_qq   = "常態分布的 Q-Q 圖"
)

# qq_2：左偏在上、右偏在下，左側 hist、右側 QQ
qq_2 <- make_hist_qq(
    dat = df,
    levels_vec = c("左偏分布", "右偏分布"),
    main_title_hist = "左偏/右偏分布的直方圖（上：左偏；下：右偏）",
    main_title_qq   = "左偏/右偏分布的 Q-Q 圖（上：左偏；下：右偏）"
)

# qq_3：高峰在上、低峰在下，左側 hist、右側 QQ
qq_3 <- make_hist_qq(
    dat = df,
    levels_vec = c("高峰分布", "低峰分布"),
    main_title_hist = "高峰/低峰分布的直方圖（上：高峰；下：低峰）",
    main_title_qq   = "高峰/低峰分布的 Q-Q 圖（上：高峰；下：低峰）"
)
