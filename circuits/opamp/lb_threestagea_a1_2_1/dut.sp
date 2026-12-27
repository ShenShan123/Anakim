* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_threestagea_a1_2_1 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 ib ib vdd vdd ${pmos} ${tail}
${prefix}3 n7 n6 vss vss ${nmos} ${tail}
${prefix}4 n7 ip n8 n8 ${pmos} ${inp}
${prefix}5 n6 im n8 n8 ${pmos} ${inp}
${prefix}6 n8 ib vdd vdd ${pmos} ${tail}
${prefix}7 n9 n9 vss vss ${nmos} ${tail}
${prefix}8 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n10 ib vdd vdd ${pmos} ${tail}
${prefix}10 n10 n9 vss vss ${nmos} ${tail}
${prefix}11 out n10 vss vss ${nmos} ${sink}
${prefix}12 out ib vdd vdd ${pmos} ${drive}
C13 n7 out 'ccpf*1p'
C14 n10 out 'ccpf*1p'
.ends lb_threestagea_a1_2_1
