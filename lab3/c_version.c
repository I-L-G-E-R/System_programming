#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {

  if (argc != 4) {
    fprintf(stderr, "Нужно три аргумента\n", argv[0]);
    return 1;
  }

  long a = atol(argv[1]); //строка в long
  long b = atol(argv[2]);
  long c = atol(argv[3]);

  if (c == 0) {
    fprintf(stderr, "Ошибка: Деление на ноль.\n");
    return 1;
  }

  long result = ((((c * b) + a) - b) / c);

  printf("%ld\n", result);

  return 0;
}
