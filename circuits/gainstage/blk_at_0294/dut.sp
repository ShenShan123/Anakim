* Adapted from Analog Circuits SKY130. analogtobi_0294, core. See docs/blocks.md.
.subckt blk_at_0294 ib1 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb1 n11 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}3 n11 vb4 vss vss ${nmos} ${width}
${prefix}4 n13 vb4 vss vss ${nmos} ${width}
${prefix}5 n13 vin1 ib1 vdd ${pmos} ${mir}
${prefix}6 n11 vin2 ib1 vdd ${pmos} ${mir}
${prefix}7 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 vout2 vb2 n12 vdd ${pmos} ${mir}
${prefix}10 vout1 vb2 n14 vdd ${pmos} ${mir}
.ends blk_at_0294
