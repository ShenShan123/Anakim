* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a73_3 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vss vss ${nmos} ${tail}
${prefix}4 n8 n8 n9 n9 ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n11 n7 n7 ${nmos} ${tail}
${prefix}7 out n10 vss vss ${nmos} ${sink}
${prefix}8 n8 n6 vss vss ${nmos} ${tail}
${prefix}9 n12 n6 vss vss ${nmos} ${tail}
${prefix}10 n11 n7 vss vss ${nmos} ${tail}
${prefix}11 n13 im n14 n14 ${nmos} ${inp}
${prefix}12 n15 ip n14 n14 ${nmos} ${inp}
${prefix}13 n14 ib n12 n12 ${nmos} ${tail}
${prefix}14 n10 n8 n15 n15 ${pmos} ${mir}
${prefix}15 out n8 n16 n16 ${pmos} ${drive}
${prefix}16 n11 n8 n13 n13 ${pmos} ${mir}
${prefix}17 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n16 n9 vdd vdd ${pmos} ${mir}
C20 out vss 'ccpf*1p'
.ends lb_twostagea_a73_3
