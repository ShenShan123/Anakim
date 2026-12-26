* AnalogGym LDO with lead compensation
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_lead_ldo vref out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vdd vdd ${pmos} ${tail}
${prefix}2 n7 ib vdd vdd ${pmos} ${tail}
${prefix}3 n8 ib vdd vdd ${pmos} ${tail}
${prefix}4 n9 ib vdd vdd ${pmos} ${tail}
${prefix}5 n10 ib vdd vdd ${pmos} ${tail}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n13 ib vdd vdd ${pmos} ${tail}
${prefix}9 n14 ib vdd vdd ${pmos} ${tail}
${prefix}10 out n14 vdd vdd ${pmos} ${drive} M=8
${prefix}11 n15 n12 n14 n14 ${pmos} ${mir}
${prefix}12 n16 fb n10 n10 ${pmos} ${inp}
${prefix}13 n17 vref n10 n10 ${pmos} ${inp}
${prefix}14 n9 n9 vss vss ${nmos} ${tail}
${prefix}15 n7 n9 n18 vss ${nmos} ${tail}
${prefix}16 n8 n9 n19 vss ${nmos} ${tail}
${prefix}17 n11 n9 n16 vss ${nmos} ${tail}
${prefix}18 n12 n9 n17 vss ${nmos} ${tail}
${prefix}19 n18 n7 vss vss ${nmos} ${tail}
${prefix}20 n19 n7 vss vss ${nmos} ${tail}
${prefix}21 n16 n7 vss vss ${nmos} ${tail}
${prefix}22 n17 n7 vss vss ${nmos} ${tail}
${prefix}23 n15 n13 vss vss ${nmos} ${tail}
${prefix}24 n13 n13 vss vss ${nmos} ${tail}
Rtop out fb 100k
Rbot fb vss 400k
C27 n17 out 'ccpf*1p'
Clead out fb 'ccpf*1p'
.ends git_lead_ldo
