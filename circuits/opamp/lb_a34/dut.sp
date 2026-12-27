* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a34 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${sink}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 out im n10 n10 ${nmos} ${inp}
${prefix}6 n8 n7 vss vss ${nmos} ${tail}
${prefix}7 n9 ip n10 n10 ${nmos} ${inp}
${prefix}8 n10 ib n7 n7 ${nmos} ${tail}
${prefix}9 n6 n7 vss vss ${nmos} ${tail}
${prefix}10 out n8 n11 n11 ${pmos} ${drive}
${prefix}11 n11 n9 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a34
