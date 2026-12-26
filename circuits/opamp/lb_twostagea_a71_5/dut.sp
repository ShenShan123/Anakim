* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a71_5 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vss vss ${nmos} ${tail}
${prefix}4 n8 n8 n9 n9 ${pmos} ${mir}
${prefix}5 n10 n10 n11 n11 ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n6 vss vss ${nmos} ${tail}
${prefix}9 out n13 vss vss ${nmos} ${sink}
${prefix}10 n13 n7 vss vss ${nmos} ${tail}
${prefix}11 n10 n6 vss vss ${nmos} ${tail}
${prefix}12 n14 n6 vss vss ${nmos} ${tail}
${prefix}13 n15 im n16 n16 ${nmos} ${inp}
${prefix}14 n17 ip n16 n16 ${nmos} ${inp}
${prefix}15 n16 ib n14 n14 ${nmos} ${tail}
${prefix}16 out n10 n12 n12 ${pmos} ${drive}
${prefix}17 n13 n8 n17 n17 ${pmos} ${mir}
${prefix}18 n7 n8 n15 n15 ${pmos} ${mir}
${prefix}19 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}20 n17 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n11 n12 vdd vdd ${pmos} ${mir}
C22 n13 out 'ccpf*1p'
.ends lb_twostagea_a71_5
