# PicoShrike

porting <a href="https://github.com/YosysHQ/picorv32">picorv32</a> to <a href="https://github.com/vicharak-in/shrike/">shrike lite</a>

```
Min-placement step: Set up placement.
There are 240 instances. After combining instances in chains, there are 184 instances to place.
There are 1070 nets in the design, 5 of which have fanout larger than 49. Average fanout is 3.26.
There is 1 clock in the design.
Resource usages:
 Type=L: Capacity=140 Utilized=208 NumInst=154. [ChainLen=1]=144 [ChainLen=2]=1 [ChainLen=3]=2 [ChainLen=8]=7
 Type=M: Capacity=40 Utilized=11 NumInst=11. [ChainLen=1]=11
 Type=IOB: Capacity=184 Utilized=19 NumInst=19.
 Resource over-use on combined types=L,M: Capacity=140,- Utilized=208,11, NumInst=154,11
 There won't be feasible placement because of resource over-use. Pleaes adjust the floorplan.

FATAL ERROR: The design cannot fit into the current geometry.
```

IDK how to optimize it. I have disabled all features in the RISC-V core and implemented a very basic BRAM interface. Maybe
it's not phyisically possible as I have only 1120 LUTs and the routing software chokes as we near high utilization. Maybe it is
possible. idk, I am not a stinky EE.
