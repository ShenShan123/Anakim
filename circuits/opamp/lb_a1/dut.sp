* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a1 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${drive}
${prefix}2 ib ib vdd vdd ${pmos} ${mir}
${prefix}3 out n6 vss vss ${nmos} ${sink}
${prefix}4 n6 ip n7 n7 ${pmos} ${inp}
${prefix}5 n7 ib vdd vdd ${pmos} ${tail}
${prefix}6 out im n7 n7 ${pmos} ${inp}
Cout out vss 'ccpf*1p'
.ends lb_a1
