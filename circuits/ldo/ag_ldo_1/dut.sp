* Adapted from AnalogGym, see docs/source-audit.md for attribution and sizing changes.
.subckt ag_ldo_1 vref out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
Cout out vss 'ccpf*1p'
${prefix}1 out n11 vdd vdd ${pmos} ${drive} M=8
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n11 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n11 ib vss vss ${nmos} ${tail}
${prefix}6 ib ib vss vss ${nmos} ${tail}
${prefix}7 n14 ib vss vss ${nmos} ${tail}
${prefix}8 n13 fb n14 vss ${nmos} ${inp}
${prefix}9 n12 vref n14 vss ${nmos} ${inp}
Rtop out fb 100k
Rbot fb vss 400k
.ends ag_ldo_1
