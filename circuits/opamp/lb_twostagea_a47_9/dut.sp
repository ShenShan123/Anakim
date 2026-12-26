* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a47_9 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}2 n8 n8 n9 n9 ${nmos} ${tail}
${prefix}3 n10 n10 vss vss ${nmos} ${tail}
${prefix}4 n7 n7 vss vss ${nmos} ${tail}
${prefix}5 ib ib vdd vdd ${pmos} ${tail}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n7 vss vss ${nmos} ${tail}
${prefix}8 out n8 n10 n10 ${nmos} ${sink}
${prefix}9 n12 n6 n13 n13 ${nmos} ${tail}
${prefix}10 n14 n6 n15 n15 ${nmos} ${tail}
${prefix}11 n15 n7 vss vss ${nmos} ${tail}
${prefix}12 n13 n7 vss vss ${nmos} ${tail}
${prefix}13 n9 n10 vss vss ${nmos} ${tail}
${prefix}14 n6 ib vdd vdd ${pmos} ${tail}
${prefix}15 n8 ib vdd vdd ${pmos} ${tail}
${prefix}16 out n12 vdd vdd ${pmos} ${drive}
${prefix}17 n12 n11 n16 n16 ${pmos} ${mir}
${prefix}18 n14 n11 n17 n17 ${pmos} ${mir}
${prefix}19 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}20 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n15 im n18 n18 ${pmos} ${inp}
${prefix}22 n13 ip n18 n18 ${pmos} ${inp}
${prefix}23 n18 ib vdd vdd ${pmos} ${tail}
C24 n12 out 'ccpf*1p'
.ends lb_twostagea_a47_9
