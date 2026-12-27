* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a34_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 out ib vss vss ${nmos} ${sink}
${prefix}8 n12 ip n13 n13 ${nmos} ${inp}
${prefix}9 n9 ib vss vss ${nmos} ${tail}
${prefix}10 n10 ib vss vss ${nmos} ${tail}
${prefix}11 n11 im n13 n13 ${nmos} ${inp}
${prefix}12 n13 n6 n8 n8 ${nmos} ${tail}
${prefix}13 n7 n8 vss vss ${nmos} ${tail}
${prefix}14 out n12 vdd vdd ${pmos} ${drive}
${prefix}15 n12 n10 n14 n14 ${pmos} ${mir}
${prefix}16 n6 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n14 n11 vdd vdd ${pmos} ${mir}
C18 n12 out 'ccpf*1p'
.ends lb_twostagea_a34_7
