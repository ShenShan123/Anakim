* Adapted from Analog Circuits SKY130. analogtobi_0959, core. See docs/blocks.md.
.subckt blk_at_0959 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n6 vb2 n8 vdd ${pmos} ${mir}
${prefix}2 vss vin1 n9 vdd ${pmos} ${mir}
${prefix}3 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n6 vss vss ${nmos} ${width}
${prefix}6 n6 n6 vss vss ${nmos} ${width}
${prefix}7 n7 vb1 n9 vss ${nmos} ${width}
${prefix}8 vdd vin1 n8 vss ${nmos} ${width}
C9 vout1 vss 1p
R10 vout1 vss 10k
.ends blk_at_0959
