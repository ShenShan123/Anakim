* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_threestagea_a1_1_6 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
C1 n6 out 'ccpf*1p'
C2 n7 out 'ccpf*1p'
${prefix}3 n8 n9 vss vss ${nmos} ${tail}
${prefix}4 n10 ib vdd vdd ${pmos} ${tail}
${prefix}5 n9 ib vdd vdd ${pmos} ${tail}
${prefix}6 n11 n11 vss vss ${nmos} ${tail}
${prefix}7 n6 n11 vss vss ${nmos} ${tail}
${prefix}8 n12 ib vdd vdd ${pmos} ${tail}
${prefix}9 n11 ip n12 n12 ${pmos} ${inp}
${prefix}10 n6 im n12 n12 ${pmos} ${inp}
${prefix}11 n7 n9 vss vss ${nmos} ${tail}
${prefix}12 n13 n6 vss vss ${nmos} ${tail}
${prefix}13 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}15 out n10 n14 n14 ${nmos} ${sink}
${prefix}16 n14 n7 vss vss ${nmos} ${tail}
${prefix}17 out n8 n15 n15 ${pmos} ${drive}
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n10 vss vss ${nmos} ${tail}
${prefix}20 n9 n9 vss vss ${nmos} ${tail}
${prefix}21 n8 n8 n16 n16 ${pmos} ${mir}
${prefix}22 n16 n15 vdd vdd ${pmos} ${mir}
${prefix}23 ib ib vdd vdd ${pmos} ${tail}
.ends lb_threestagea_a1_1_6
