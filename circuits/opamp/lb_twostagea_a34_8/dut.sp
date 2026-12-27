* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a34_8 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}3 n9 n9 vss vss ${nmos} ${tail}
${prefix}4 n6 n6 vss vss ${nmos} ${tail}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n6 vss vss ${nmos} ${tail}
${prefix}9 out ib n13 n13 ${nmos} ${sink}
${prefix}10 n14 ip n15 n15 ${nmos} ${inp}
${prefix}11 n11 n6 vss vss ${nmos} ${tail}
${prefix}12 n12 im n15 n15 ${nmos} ${inp}
${prefix}13 n15 n7 n9 n9 ${nmos} ${tail}
${prefix}14 n13 n6 vss vss ${nmos} ${tail}
${prefix}15 n8 n9 vss vss ${nmos} ${tail}
${prefix}16 out n14 vdd vdd ${pmos} ${drive}
${prefix}17 n14 n10 n16 n16 ${pmos} ${mir}
${prefix}18 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n16 n12 vdd vdd ${pmos} ${mir}
C20 n14 out 'ccpf*1p'
.ends lb_twostagea_a34_8
