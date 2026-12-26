* Adapted from Analog Circuits SKY130. analogtobi_0985, core. See docs/blocks.md.
.subckt blk_at_0985 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb3 n14 vdd ${pmos} ${mir}
${prefix}2 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n11 vss vss ${nmos} ${width}
${prefix}7 n13 n11 vss vss ${nmos} ${width}
${prefix}8 vout1 vb2 n12 vss ${nmos} ${width}
${prefix}9 n11 vb2 n13 vss ${nmos} ${width}
${prefix}10 n9 vb1 vss vss ${nmos} ${width}
${prefix}11 n10 vin1 n9 vss ${nmos} ${width}
${prefix}12 n8 vin2 n9 vss ${nmos} ${width}
C13 vout1 vss 1p
.ends blk_at_0985
