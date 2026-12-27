* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a72_1 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 out n11 vss vss ${nmos} ${sink}
${prefix}7 n9 n7 vss vss ${nmos} ${tail}
${prefix}8 n10 n7 vss vss ${nmos} ${tail}
${prefix}9 n11 n8 vss vss ${nmos} ${tail}
${prefix}10 n12 im n13 n13 ${nmos} ${inp}
${prefix}11 n14 ip n13 n13 ${nmos} ${inp}
${prefix}12 n13 ib n7 n7 ${nmos} ${tail}
${prefix}13 n6 n7 vss vss ${nmos} ${tail}
${prefix}14 out n9 vdd vdd ${pmos} ${drive}
${prefix}15 n11 n10 n14 n14 ${pmos} ${mir}
${prefix}16 n8 n10 n12 n12 ${pmos} ${mir}
${prefix}17 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n14 n9 vdd vdd ${pmos} ${mir}
C19 n11 out 'ccpf*1p'
.ends lb_twostagea_a72_1
