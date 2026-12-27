* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a47_1 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 ib ib n6 n6 ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n6 vss vss ${nmos} ${tail}
${prefix}6 n8 n6 vss vss ${nmos} ${tail}
${prefix}7 out n9 vss vss ${nmos} ${sink}
${prefix}8 n9 ib n10 n10 ${nmos} ${tail}
${prefix}9 n11 ib n12 n12 ${nmos} ${tail}
${prefix}10 n12 n6 vss vss ${nmos} ${tail}
${prefix}11 n10 n6 vss vss ${nmos} ${tail}
${prefix}12 out n7 vdd vdd ${pmos} ${drive}
${prefix}13 n9 n8 n13 n13 ${pmos} ${mir}
${prefix}14 n11 n8 n14 n14 ${pmos} ${mir}
${prefix}15 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n12 im n15 n15 ${pmos} ${inp}
${prefix}18 n10 ip n15 n15 ${pmos} ${inp}
${prefix}19 n15 n7 vdd vdd ${pmos} ${mir}
C20 n9 out 'ccpf*1p'
.ends lb_twostagea_a47_1
