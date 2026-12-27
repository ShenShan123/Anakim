* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a1_1 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 ib ib vdd vdd ${pmos} ${mir}
${prefix}3 out n7 vss vss ${nmos} ${sink}
${prefix}4 n7 n6 vss vss ${nmos} ${tail}
${prefix}5 out ib vdd vdd ${pmos} ${drive}
${prefix}6 n7 ip n8 n8 ${pmos} ${inp}
${prefix}7 n6 im n8 n8 ${pmos} ${inp}
${prefix}8 n8 ib vdd vdd ${pmos} ${tail}
C9 n7 out 'ccpf*1p'
.ends lb_twostagea_a1_1
