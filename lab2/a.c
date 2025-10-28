#include <stdio.h>
#include <stdlib.h>

int sum_of_digits(long long n) {
    int sum = 0;
    while (n != 0) {
        sum += n % 10;
        n /= 10;
    }
    return sum;
}

int main() {
    long long N = 4731757613;
    int result = sum_of_digits(N);
    printf("Sum of digits: %d\n", result);
    return 0;
}
