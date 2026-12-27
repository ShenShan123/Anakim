* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a92_9 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}3 ib ib vss vss ${nmos} ${tail}
${prefix}4 n9 n9 n10 n10 ${nmos} ${tail}
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n11 ib vss vss ${nmos} ${tail}
${prefix}8 n8 ib vss vss ${nmos} ${tail}
${prefix}9 n12 n7 n13 n13 ${nmos} ${tail}
${prefix}10 n13 im n8 n8 ${nmos} ${inp}
${prefix}11 n14 ip n8 n8 ${nmos} ${inp}
${prefix}12 n10 n6 vss vss ${nmos} ${tail}
${prefix}13 n15 n7 n14 n14 ${nmos} ${tail}
${prefix}14 out n9 n6 n6 ${nmos} ${sink}
${prefix}15 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}17 out n15 vdd vdd ${pmos} ${drive}
${prefix}18 n9 n11 vdd vdd ${pmos} ${mir}
C19 out vss 'ccpf*1p'
.ends lb_twostagea_a92_9
