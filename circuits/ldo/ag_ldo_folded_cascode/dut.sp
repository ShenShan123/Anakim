* Adapted from AnalogGym, see docs/source-audit.md for attribution and sizing changes.
.subckt ag_ldo_folded_cascode vref out bias vdd vss
Rtop out fb 100k
Rbot fb vss 400k
${prefix}1 out n11 vdd vdd ${pmos} ${drive} M=8
${prefix}2 n12 fb n13 vss ${nmos} ${inp}
${prefix}3 n14 vref n13 vss ${nmos} ${inp}
${prefix}4 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n13 bias vss vss ${nmos} ${tail}
${prefix}7 n11 bias n14 vdd ${pmos} ${mir}
${prefix}8 n15 bias n12 vdd ${pmos} ${mir}
${prefix}9 n15 bias vss vss ${nmos} ${tail}
${prefix}10 n11 bias vss vss ${nmos} ${tail}
C11 n12 out 'ccpf*1p'
R12 n12 n11 10k
.ends ag_ldo_folded_cascode
