* Adapted from Analog Circuits SKY130. analogtobi_1065, core. See docs/blocks.md.
.subckt blk_at_1065 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n12 vdd vb2 ${pmos} ${mir}
${prefix}2 vout1 n12 vdd vb2 ${pmos} ${mir}
${prefix}3 n8 n13 vss vss ${nmos} ${width}
${prefix}4 n9 n13 vss vss ${nmos} ${width}
${prefix}5 vout2 vout1 n9 vss ${nmos} ${width}
${prefix}6 vout1 vout2 n9 vss ${nmos} ${width}
${prefix}7 n10 vout1 n8 vss ${nmos} ${width}
${prefix}8 n11 vout2 n8 vss ${nmos} ${width}
${prefix}9 vout2 vin1 n10 vss ${nmos} ${width}
${prefix}10 vout1 vin2 n11 vss ${nmos} ${width}
${prefix}11 n12 vb1 n13 vss ${nmos} ${width}
C12 vout1 vss 1p
C13 vout2 vss 1p
.ends blk_at_1065
