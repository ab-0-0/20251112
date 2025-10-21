# 引入模塊
import numpy as np
import pandas as pd

# 定義函式
def simulate_med_data(n=100, seed=2025):
  
    # 設定隨機種子
    np.random.seed(seed)

    # 病人特徵
    age = np.random.normal(loc=65, scale=10, size=n)
    sex = np.random.binomial(n=1, p=0.5, size=n)  # 0 = Female, 1 = Male
    severity = np.random.normal(loc=0, scale=1, size=n)

    # 治療傾向：重症 & 男性更可能接受治療
    linpred_treat = -0.3 + 1.2 * severity + 0.2 * sex
    p_treat = 1 / (1 + np.exp(-linpred_treat))
    treat = np.random.binomial(n=1, p=p_treat)

    # 真實 outcome 機制
    beta_treat = -6
    beta_sev   = 8
    beta_age   = 0.3
    beta_sex   = 5
    beta_int   = -5

    # 線性合成並加入雜訊為結果
    outcome = (
        150
        + beta_treat * treat
        + beta_sev * severity
        + beta_age * (age - 65)
        + beta_sex * sex
        + beta_int * (treat * severity)
        + np.random.normal(loc=0, scale=5, size=n)
    )

    # 建立 DataFrame
    df = pd.DataFrame({
        "outcome": outcome,
        "treat": np.where(treat == 1, "Treatment", "Placebo"),
        "age": age,
        "sex": np.where(sex == 1, "Male", "Female"),
        "severity": severity
    })

    # 部分數值變項更改型別為類別變項
    df["treat"] = pd.Categorical(df["treat"], categories=["Placebo", "Treatment"])
    df["sex"] = pd.Categorical(df["sex"], categories=["Female", "Male"])

    # 返回值
    return df
