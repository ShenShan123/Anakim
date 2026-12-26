* Adapted from Analog Circuits SKY130. analogtobi_0991, core. See docs/blocks.md.
.subckt blk_at_0991 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb2 n13 vdd ${pmos} ${mir}
${prefix}2 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n12 n8 vss vss ${nmos} ${width}
${prefix}8 vout1 vb3 n12 vss ${nmos} ${width}
${prefix}9 n10 vb1 vss vss ${nmos} ${width}
${prefix}10 n11 vin1 n10 vss ${nmos} ${width}
${prefix}11 n9 vin2 n10 vss ${nmos} ${width}
C12 vout1 vss 1p
.ends blk_at_0991
