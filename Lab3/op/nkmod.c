#include <linux/init.h>
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/netfilter.h>
#include <linux/netfilter_ipv4.h>
#include <linux/ip.h>
#include <linux/udp.h>     // <-- Quan trọng để định nghĩa struct udphdr
#include <linux/skbuff.h>

static struct nf_hook_ops *nf_hook_ex_ops = NULL;

#define ALLOWED_IP "10.204.2.4"
#define DNS_PORT  __constant_htons(53)

static unsigned int nf_hook_ex(void *priv, struct sk_buff *skb, const struct nf_hook_state *state)
{
    struct iphdr *iph;
    struct udphdr *udph;
    char dipaddr[16];

    if (!skb)
        return NF_ACCEPT;

    iph = ip_hdr(skb);
    snprintf(dipaddr, 16, "%pI4", &iph->daddr);

    // Cho phép IP đích là ALLOWED_IP
    if (strncmp(dipaddr, ALLOWED_IP, strlen(ALLOWED_IP)) == 0) {
        return NF_ACCEPT;
    }

    // Cho phép loopback
    if (strncmp(dipaddr, "127.0.0.1", 9) == 0) {
        return NF_ACCEPT;
    }

    // Kiểm tra UDP port DNS
    if (iph->protocol == IPPROTO_UDP) {
        // Kiểm tra xem header có đủ dữ liệu không
        if (skb_linearize(skb) == 0) {
            udph = udp_hdr(skb);
            if (udph->dest == DNS_PORT || udph->source == DNS_PORT) {
                return NF_ACCEPT;
            }
        }
    }

    // Nếu không thỏa điều kiện nào → DROP
    printk(KERN_INFO "Packet dropped: %s\n", dipaddr);
    return NF_DROP;
}


/* Được gọi khi sử dụng lệnh 'insmod' */
static int __init kmod_init(void) {
	nf_hook_ex_ops = (struct nf_hook_ops*)kcalloc(1,  sizeof(struct nf_hook_ops), GFP_KERNEL);
	if (nf_hook_ex_ops != NULL) {

		/* đây là hàm callback `nf_hook_ex` kiểu nf_hookfn - định nghĩa trong include/linux/netfilter.h, line 47
				- các tham số của hook mà người dùng định nghĩa phải khớp với kiểu nf_hookfn */ 
		nf_hook_ex_ops->hook = (nf_hookfn*)nf_hook_ex;
		
		/* Sự kiện mà hook này đăng ký  */
		nf_hook_ex_ops->hooknum = NF_INET_POST_ROUTING;//hook noi local out 

		/* Chỉ xử lý các Internet (IPv4) packet  */
		nf_hook_ex_ops->pf = NFPROTO_IPV4;

		/* Cài đặt độ ưu tiên của hook này ở mức độ cao nhất*/
		nf_hook_ex_ops->priority = NF_IP_PRI_FIRST;
		
		nf_register_net_hook(&init_net, nf_hook_ex_ops);
	}
	return 0;
}


static void __exit kmod_exit(void) {
	if(nf_hook_ex_ops != NULL) {
		nf_unregister_net_hook(&init_net, nf_hook_ex_ops);
		kfree(nf_hook_ex_ops);
	}
	printk(KERN_INFO "Exit");
}

module_init(kmod_init);
module_exit(kmod_exit);

MODULE_LICENSE("GPL");
