* Adapted from Analog Circuits SKY130. analogtobi_0319, core. See docs/blocks.md.
.subckt blk_at_0319 ib1 vb1 vb2 vb3 vdd vin1 vout1 vss
${prefix}1 n11 vin1 ib1 vss ${nmos} ${width}
${prefix}2 n12 vout1 ib1 vss ${nmos} ${width}
${prefix}3 n9 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n8 vss vss ${nmos} ${width}
${prefix}5 n8 vb1 n9 vss ${nmos} ${width}
${prefix}6 vout1 vb1 n10 vss ${nmos} ${width}
${prefix}7 n8 vb2 n11 vdd ${pmos} ${mir}
${prefix}8 vout1 vb2 n12 vdd ${pmos} ${mir}
${prefix}9 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n12 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_0319
