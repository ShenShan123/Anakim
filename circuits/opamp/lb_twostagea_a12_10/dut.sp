* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a12_10 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 ip n8 n8 ${nmos} ${inp}
${prefix}4 out ib vss vss ${nmos} ${sink}
${prefix}5 n6 ib vss vss ${nmos} ${tail}
${prefix}6 n9 im n8 n8 ${nmos} ${inp}
${prefix}7 n8 ib vss vss ${nmos} ${tail}
${prefix}8 n7 n6 n10 n10 ${pmos} ${mir}
${prefix}9 out n6 n11 n11 ${pmos} ${drive}
${prefix}10 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n6 n12 n12 ${pmos} ${mir}
${prefix}13 n11 n7 vdd vdd ${pmos} ${mir}
C14 out vss 'ccpf*1p'
.ends lb_twostagea_a12_10
