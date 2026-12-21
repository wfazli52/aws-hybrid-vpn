# Lesson: Office to AWS VPN with automatic failover

## The problem

Companies rarely move everything to the cloud at once. Office computers need private access to cloud servers, and one broken tunnel should not stop work.

## How it works

1. **Phase 1 (IKEv2)**: the two sides prove who they are with a shared key.
2. **Phase 2 (IPsec)**: they encrypt the actual traffic.
3. **BGP** runs inside each tunnel. The office announces `10.10.0.0/16`, and AWS announces the VPC.
4. If a tunnel dies, BGP stops hearing from it and uses the other. The timers here allow 30 seconds.

Read `office-router.tftpl` beside your CCNA notes on routing and VPNs. The MSS setting makes packets small enough to fit once encryption is added.

## Break it on purpose

1. In `office-router.tftpl`, delete the `neighbor ... activate` line and run `terraform test`. The BGP test fails.
2. Set `office_asn` to `64512`. It is refused, because AWS already uses that number here.

## Interview questions

**Why BGP and not static routes?** BGP notices a failure and switches over by itself.

**VPN or Direct Connect?** A VPN is quick and cheap but uses the internet. Direct Connect is a private line with steadier speed, and it costs more and takes longer to get.

**The tunnel is up but nothing gets through. What do you check?** BGP neighbors, routes on both sides, security groups, then packet size.
