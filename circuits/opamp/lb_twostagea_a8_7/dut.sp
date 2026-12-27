* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a8_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 out ib vss vss ${nmos} ${sink}
${prefix}4 n7 ip n8 n8 ${nmos} ${inp}
${prefix}5 n6 im n8 n8 ${nmos} ${inp}
${prefix}6 n8 ib vss vss ${nmos} ${tail}
${prefix}7 out n7 vdd vdd ${pmos} ${drive}
${prefix}8 n7 n6 vdd vdd ${pmos} ${mir}
C9 n7 out 'ccpf*1p'
.ends lb_twostagea_a8_7
