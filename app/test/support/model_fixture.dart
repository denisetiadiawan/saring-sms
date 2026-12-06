Map<String, dynamic> modelFixture() => {
  'classOrder': ['Normal', 'Penipuan', 'Promosi'],
  'vectorizer': {
    'vocabulary': {'kabar': 0, 'otp': 1, 'diskon': 2},
    'idf': [1.0, 1.0, 1.0],
  },
  'models': {
    'Multinomial Naive Bayes': {
      'type': 'multinomial_nb',
      'classLogPrior': [0.0, 0.0, 0.0],
      'featureLogProb': [
        [0.0, -10.0, -10.0],
        [-10.0, 0.0, -10.0],
        [-10.0, -10.0, 0.0],
      ],
    },
    'Logistic Regression': {
      'type': 'logistic_regression',
      'intercepts': [0.0, 0.0, 0.0],
      'coefficients': [
        [10.0, -10.0, -10.0],
        [-10.0, 10.0, -10.0],
        [-10.0, -10.0, 10.0],
      ],
    },
  },
};
