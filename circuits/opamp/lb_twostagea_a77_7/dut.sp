* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_twostagea_a77_7 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 n9 n9 ${nmos} ${tail}
${prefix}4 n9 n9 vss vss ${nmos} ${tail}
${prefix}5 ib ib n10 n10 ${pmos} ${tail}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 out n7 vss vss ${nmos} ${sink}
${prefix}8 n11 n8 n12 n12 ${nmos} ${tail}
${prefix}9 n13 n7 vss vss ${nmos} ${tail}
${prefix}10 n12 n9 vss vss ${nmos} ${tail}
${prefix}11 n14 im n15 n15 ${nmos} ${inp}
${prefix}12 n16 ip n15 n15 ${nmos} ${inp}
${prefix}13 n15 n6 n13 n13 ${nmos} ${tail}
${prefix}14 out n11 vdd vdd ${pmos} ${drive}
${prefix}15 n11 ib n16 n16 ${pmos} ${tail}
${prefix}16 n6 n10 vdd vdd ${pmos} ${mir}
${prefix}17 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}18 n8 ib n14 n14 ${pmos} ${tail}
${prefix}19 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n16 n10 vdd vdd ${pmos} ${mir}
C21 n11 out 'ccpf*1p'
.ends lb_twostagea_a77_7
