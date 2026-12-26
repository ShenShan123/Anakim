* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a55_5 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}4 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}5 n11 n11 n12 n12 ${pmos} ${mir}
${prefix}6 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n9 ib vss vss ${nmos} ${tail}
${prefix}9 out n14 vss vss ${nmos} ${sink}
${prefix}10 n14 n7 n6 n6 ${nmos} ${tail}
${prefix}11 n11 ib vss vss ${nmos} ${tail}
${prefix}12 n8 n6 vss vss ${nmos} ${tail}
${prefix}13 n15 im n16 n16 ${nmos} ${inp}
${prefix}14 n17 ip n16 n16 ${nmos} ${inp}
${prefix}15 n16 ib vss vss ${nmos} ${tail}
${prefix}16 out n11 n13 n13 ${pmos} ${drive}
${prefix}17 n14 n9 n17 n17 ${pmos} ${mir}
${prefix}18 n7 n9 n15 n15 ${pmos} ${mir}
${prefix}19 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n12 n13 vdd vdd ${pmos} ${mir}
C22 n14 out 'ccpf*1p'
.ends lb_twostagea_a55_5
