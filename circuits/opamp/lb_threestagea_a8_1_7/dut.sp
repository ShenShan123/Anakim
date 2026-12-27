* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_threestagea_a8_1_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 ip n8 n8 ${nmos} ${inp}
${prefix}4 n6 im n8 n8 ${nmos} ${inp}
${prefix}5 n8 ib vss vss ${nmos} ${tail}
${prefix}6 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n7 vss vss ${nmos} ${tail}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n10 ib vss vss ${nmos} ${tail}
${prefix}11 out ib vss vss ${nmos} ${sink}
${prefix}12 out n10 vdd vdd ${pmos} ${drive}
C13 n7 out 'ccpf*1p'
C14 n10 out 'ccpf*1p'
.ends lb_threestagea_a8_1_7
