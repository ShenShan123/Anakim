* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a81_5 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vss vss ${nmos} ${tail}
${prefix}4 n8 n8 n9 n9 ${nmos} ${tail}
${prefix}5 n10 n10 n11 n11 ${pmos} ${mir}
${prefix}6 n12 n12 n13 n13 ${pmos} ${mir}
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n6 vss vss ${nmos} ${tail}
${prefix}10 out n15 vss vss ${nmos} ${sink}
${prefix}11 n15 n8 n7 n7 ${nmos} ${tail}
${prefix}12 n12 n6 vss vss ${nmos} ${tail}
${prefix}13 n16 n6 vss vss ${nmos} ${tail}
${prefix}14 n9 n7 vss vss ${nmos} ${tail}
${prefix}15 n17 im n18 n18 ${nmos} ${inp}
${prefix}16 n19 ip n18 n18 ${nmos} ${inp}
${prefix}17 n18 ib n16 n16 ${nmos} ${tail}
${prefix}18 out n12 n14 n14 ${pmos} ${drive}
${prefix}19 n15 n10 n19 n19 ${pmos} ${mir}
${prefix}20 n8 n10 n17 n17 ${pmos} ${mir}
${prefix}21 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}22 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}23 n13 n14 vdd vdd ${pmos} ${mir}
C24 n15 out 'ccpf*1p'
.ends lb_twostagea_a81_5
