enum Environment { dev, prod }

class Env {
  Env._();

  static Environment current = Environment.dev;

  static bool get isDev => current == Environment.dev;
  static bool get isProd => current == Environment.prod;
}