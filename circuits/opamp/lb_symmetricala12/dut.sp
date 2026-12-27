* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala12 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${tail}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}6 n9 n6 vss vss ${nmos} ${tail}
${prefix}7 out n7 vss vss ${nmos} ${sink}
${prefix}8 n6 im n11 n11 ${pmos} ${inp}
${prefix}9 out n9 n8 n8 ${pmos} ${drive}
${prefix}10 n7 ip n11 n11 ${pmos} ${inp}
${prefix}11 n11 ib vdd vdd ${pmos} ${tail}
${prefix}12 n10 n8 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala12
