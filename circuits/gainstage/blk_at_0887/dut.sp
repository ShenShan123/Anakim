* Adapted from Analog Circuits SKY130. analogtobi_0887, core. See docs/blocks.md.
.subckt blk_at_0887 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 n12 vdd ${pmos} ${mir}
${prefix}2 n11 n11 n8 vdd ${pmos} ${mir}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n10 vin2 n13 vdd ${pmos} ${mir}
${prefix}6 n9 vin1 n13 vdd ${pmos} ${mir}
${prefix}7 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}8 n10 vb3 vss vss ${nmos} ${width}
${prefix}9 n9 vb3 vss vss ${nmos} ${width}
${prefix}10 vout1 vb2 n10 vss ${nmos} ${width}
${prefix}11 n11 vb2 n9 vss ${nmos} ${width}
C12 vout1 vss 1p
.ends blk_at_0887
