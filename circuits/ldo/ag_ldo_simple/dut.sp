* Adapted from AnalogGym, see docs/source-audit.md for attribution and sizing changes.
.subckt ag_ldo_simple vref out bias vdd vss
Rtop out fb 100k
Rbot fb vss 400k
${prefix}1 n11 fb n12 vss ${nmos} ${inp}
${prefix}2 n13 vref n12 vss ${nmos} ${inp}
${prefix}3 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n12 bias vss vss ${nmos} ${tail}
${prefix}6 out n13 vdd vdd ${pmos} ${drive} M=8
C7 n14 out 'ccpf*1p'
R8 n14 n13 10k
.ends ag_ldo_simple
