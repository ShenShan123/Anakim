* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a46_9 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}2 n8 n8 n9 n9 ${nmos} ${tail}
${prefix}3 n10 n10 vss vss ${nmos} ${tail}
${prefix}4 n7 n7 vss vss ${nmos} ${tail}
${prefix}5 ib ib vdd vdd ${pmos} ${tail}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n12 n11 n11 ${pmos} ${mir}
${prefix}8 out n8 n10 n10 ${nmos} ${sink}
${prefix}9 n13 n6 n14 n14 ${nmos} ${tail}
${prefix}10 n12 n6 n15 n15 ${nmos} ${tail}
${prefix}11 n15 n7 vss vss ${nmos} ${tail}
${prefix}12 n14 n7 vss vss ${nmos} ${tail}
${prefix}13 n9 n10 vss vss ${nmos} ${tail}
${prefix}14 n6 ib vdd vdd ${pmos} ${tail}
${prefix}15 out n13 vdd vdd ${pmos} ${drive}
${prefix}16 n13 n12 n16 n16 ${pmos} ${mir}
${prefix}17 n8 ib vdd vdd ${pmos} ${tail}
${prefix}18 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n15 im n17 n17 ${pmos} ${inp}
${prefix}20 n14 ip n17 n17 ${pmos} ${inp}
${prefix}21 n17 ib vdd vdd ${pmos} ${tail}
C22 n13 out 'ccpf*1p'
.ends lb_twostagea_a46_9
