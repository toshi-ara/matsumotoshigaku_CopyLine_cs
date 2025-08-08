data {
  int<lower=1> N;                  // 総データ数
  int<lower=1> G;                  // 群数
  int<lower=1> J;                  // ID数（被験者数）
  int<lower=1, upper=G> Group[N];  // 各観測の群
  int<lower=1, upper=J> ID[N];     // 各観測の被験者
  real Value[N];                   // 観測値
}

parameters {
  vector<lower=0>[G] mu;      // 各群の固定効果（平均）
  vector[J] alpha;            // 被験者ごとのランダム効果
  real<lower=0> sigma_alpha;  // 被験者間のばらつき（alphaの標準偏差）
  real<lower=0> sigma;        // 残差誤差
}

model {
  // 事前分布（すべてコーシー分布）
  mu ~ cauchy(150, 50);            // 各群の固定効果
  alpha ~ cauchy(0, sigma_alpha);  // 各被験者のランダム効果
  sigma_alpha ~ cauchy(5, 2);
  sigma ~ cauchy(20, 5);

  // 観測モデル（観測値が正規分布に従う）
  for (n in 1:N)
    Value[n] ~ normal(mu[Group[n]] + alpha[ID[n]], sigma);
}

generated quantities {
  real diff_12 = mu[1] - mu[2];
  real diff_13 = mu[1] - mu[3];
  real diff_23 = mu[2] - mu[3];
  real ratio_12 = mu[1] / mu[2];
  real ratio_13 = mu[1] / mu[3];
  real ratio_23 = mu[2] / mu[3];
}
