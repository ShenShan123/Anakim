* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_threestagea_a47_1_10 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
C1 n6 out 'ccpf*1p'
C2 n7 out 'ccpf*1p'
${prefix}3 n8 n9 vss vss ${nmos} ${tail}
${prefix}4 n10 ib vdd vdd ${pmos} ${tail}
${prefix}5 n9 ib vdd vdd ${pmos} ${tail}
${prefix}6 n11 n10 n12 n12 ${nmos} ${tail}
${prefix}7 n12 n9 vss vss ${nmos} ${tail}
${prefix}8 n6 n10 n13 n13 ${nmos} ${tail}
${prefix}9 n13 n9 vss vss ${nmos} ${tail}
${prefix}10 n11 n8 n14 n14 ${pmos} ${mir}
${prefix}11 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n8 n15 n15 ${pmos} ${mir}
${prefix}13 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n16 ib vdd vdd ${pmos} ${tail}
${prefix}15 n12 ip n16 n16 ${pmos} ${inp}
${prefix}16 n13 im n16 n16 ${pmos} ${inp}
${prefix}17 n7 n9 vss vss ${nmos} ${tail}
${prefix}18 n17 n6 vss vss ${nmos} ${tail}
${prefix}19 n7 n17 vdd vdd ${pmos} ${mir}
${prefix}20 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}21 out n9 vss vss ${nmos} ${sink}
${prefix}22 out n8 n18 n18 ${pmos} ${drive}
${prefix}23 n18 n7 vdd vdd ${pmos} ${mir}
${prefix}24 n10 n10 vss vss ${nmos} ${tail}
${prefix}25 n9 n9 vss vss ${nmos} ${tail}
${prefix}26 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}27 ib ib vdd vdd ${pmos} ${tail}
.ends lb_threestagea_a47_1_10
