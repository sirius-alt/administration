#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <arpa/inet.h>

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Использование: %s IP/mask\n", argv[0]);
        return 1;
    }

    char ip_str[32], mask_str[8];
    char *slash = strchr(argv[1], '/');
    if (!slash) {
        fprintf(stderr, "Ошибка: нужен формат IP/mask\n");
        return 1;
    }

    strncpy(ip_str, argv[1], slash - argv[1]);
    ip_str[slash - argv[1]] = '\0';
    strcpy(mask_str, slash + 1);

    struct in_addr ip_addr;
    if (inet_pton(AF_INET, ip_str, &ip_addr) != 1) {
        fprintf(stderr, "Неверный IP: %s\n", ip_str);
        return 1;
    }

    int mask_bits = atoi(mask_str);
    if (mask_bits < 0 || mask_bits > 32) {
        fprintf(stderr, "Неверная маска: %s\n", mask_str);
        return 1;
    }

    uint32_t ip = ntohl(ip_addr.s_addr);
    uint32_t mask = (mask_bits == 0) ? 0 : (~0U << (32 - mask_bits));
    uint32_t network = ip & mask;
    uint32_t broadcast = network | (~mask);

    for (uint32_t addr = network + 1; addr < broadcast; addr++) {
        struct in_addr a;
        a.s_addr = htonl(addr);
        printf("%s\n", inet_ntoa(a));
    }

    return 0;
}
