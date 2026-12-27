* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a10_10 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 ip n9 n9 ${nmos} ${inp}
${prefix}5 out ib vss vss ${nmos} ${sink}
${prefix}6 n6 ib vss vss ${nmos} ${tail}
${prefix}7 n7 im n9 n9 ${nmos} ${inp}
${prefix}8 n9 ib vss vss ${nmos} ${tail}
${prefix}9 n8 n6 n10 n10 ${pmos} ${mir}
${prefix}10 out n6 n11 n11 ${pmos} ${drive}
${prefix}11 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n8 vdd vdd ${pmos} ${mir}
C13 out vss 'ccpf*1p'
.ends lb_twostagea_a10_10
