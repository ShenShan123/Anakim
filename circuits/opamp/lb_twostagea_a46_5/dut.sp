* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a46_5 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${pmos} ${mir}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n12 n11 n11 ${pmos} ${mir}
${prefix}8 out n13 vss vss ${nmos} ${sink}
${prefix}9 n13 ib n14 n14 ${nmos} ${tail}
${prefix}10 n7 n6 vss vss ${nmos} ${tail}
${prefix}11 n10 n6 vss vss ${nmos} ${tail}
${prefix}12 n12 ib n15 n15 ${nmos} ${tail}
${prefix}13 n15 n6 vss vss ${nmos} ${tail}
${prefix}14 n14 n6 vss vss ${nmos} ${tail}
${prefix}15 out n7 n9 n9 ${pmos} ${drive}
${prefix}16 n13 n12 n16 n16 ${pmos} ${mir}
${prefix}17 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n15 im n17 n17 ${pmos} ${inp}
${prefix}19 n14 ip n17 n17 ${pmos} ${inp}
${prefix}20 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n9 vdd vdd ${pmos} ${mir}
C22 n13 out 'ccpf*1p'
.ends lb_twostagea_a46_5
