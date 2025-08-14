#include <linux/init.h>
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/netfilter.h>
#include <linux/netfilter_ipv4.h>
#include <linux/ip.h>
#include <linux/udp.h>   // để kiểm tra port DNS
#include <linux/tcp.h>
#include <linux/skbuff.h>
#include <linux/string.h>

static struct nf_hook_ops *nf_hook_ex_ops = NULL;

// Gán IP thật của uit.edu.vn ở đây
#define ALLOWED_IP "203.113.130.226"  // cập nhật theo IP thật bạn lookup được

static unsigned int nf_hook_ex(void *priv, struct sk_buff *skb, const struct nf_hook_state *state)
{
    struct iphdr *iph;
    struct udphdr *udph;
    struct tcphdr *tcph;
    char dest_ip[16];

    if (!skb)
        return NF_ACCEPT;

    iph = ip_hdr(skb);
    snprintf(dest_ip, 16, "%pI4", &iph->daddr);

    // Cho phép DNS (UDP port 53)
    if (iph->protocol == IPPROTO_UDP) {
        udph = udp_hdr(skb);
        if (ntohs(udph->dport) == 53 || ntohs(udph->sport) == 53) {
            printk(KERN_INFO "ALLOW: DNS packet to %s\n", dest_ip);
            return NF_ACCEPT;
        }
    }

    // Cho phép gói đến IP uit.edu.vn
    if (strncmp(dest_ip, ALLOWED_IP, strlen(ALLOWED_IP)) == 0) {
        printk(KERN_INFO "ALLOW: Packet to %s\n", dest_ip);
        return NF_ACCEPT;
    }

    // Còn lại thì chặn
    printk(KERN_INFO "DROP: Packet to %s\n", dest_ip);
    return NF_DROP;
}

static int __init kmod_init(void) {
    nf_hook_ex_ops = (struct nf_hook_ops*)kcalloc(1, sizeof(struct nf_hook_ops), GFP_KERNEL);
    if (nf_hook_ex_ops != NULL) {
        nf_hook_ex_ops->hook = (nf_hookfn*)nf_hook_ex;
        nf_hook_ex_ops->hooknum = NF_INET_LOCAL_OUT;  // Hook các gói đi ra
        nf_hook_ex_ops->pf = PF_INET;
        nf_hook_ex_ops->priority = NF_IP_PRI_FIRST;
        nf_register_net_hook(&init_net, nf_hook_ex_ops);
        printk(KERN_INFO "Module loaded: only allowing DNS and packets to %s\n", ALLOWED_IP);
    }
    return 0;
}

static void __exit kmod_exit(void) {
    if (nf_hook_ex_ops != NULL) {
        nf_unregister_net_hook(&init_net, nf_hook_ex_ops);
        kfree(nf_hook_ex_ops);
    }
    printk(KERN_INFO "Module unloaded\n");
}

module_init(kmod_init);
module_exit(kmod_exit);

MODULE_LICENSE("GPL");
