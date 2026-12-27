* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a85 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 n9 n9 ${pmos} ${mir}
${prefix}4 ib ib vdd vdd ${pmos} ${tail}
${prefix}5 n8 n6 vss vss ${nmos} ${tail}
${prefix}6 out n7 vss vss ${nmos} ${sink}
${prefix}7 n9 ib vdd vdd ${pmos} ${tail}
${prefix}8 n6 ib vdd vdd ${pmos} ${tail}
${prefix}9 out n8 n10 n10 ${pmos} ${drive}
${prefix}10 n7 n8 n11 n11 ${pmos} ${mir}
${prefix}11 n10 im n9 n9 ${pmos} ${inp}
${prefix}12 n11 ip n9 n9 ${pmos} ${inp}
Cout out vss 'ccpf*1p'
.ends lb_a85
