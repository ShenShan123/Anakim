* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a33 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${sink}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n6 vss vss ${nmos} ${tail}
${prefix}6 out im n9 n9 ${nmos} ${inp}
${prefix}7 n8 ip n9 n9 ${nmos} ${inp}
${prefix}8 n10 n6 vss vss ${nmos} ${tail}
${prefix}9 n9 ib n10 n10 ${nmos} ${tail}
${prefix}10 out n7 n11 n11 ${pmos} ${drive}
${prefix}11 n11 n8 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a33
