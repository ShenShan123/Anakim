* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a51_3 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n10 n6 n6 ${nmos} ${tail}
${prefix}6 out n9 vss vss ${nmos} ${sink}
${prefix}7 n7 ib vss vss ${nmos} ${tail}
${prefix}8 n10 n6 vss vss ${nmos} ${tail}
${prefix}9 n11 im n12 n12 ${nmos} ${inp}
${prefix}10 n13 ip n12 n12 ${nmos} ${inp}
${prefix}11 n12 ib vss vss ${nmos} ${tail}
${prefix}12 n9 n7 n13 n13 ${pmos} ${mir}
${prefix}13 out n7 n14 n14 ${pmos} ${drive}
${prefix}14 n10 n7 n11 n11 ${pmos} ${mir}
${prefix}15 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}17 n14 n8 vdd vdd ${pmos} ${mir}
C18 out vss 'ccpf*1p'
.ends lb_twostagea_a51_3
