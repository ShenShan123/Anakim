* Adapted from Analog Circuits SKY130. analogtobi_0297, core. See docs/blocks.md.
.subckt blk_at_0297 ib1 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb1 n10 vss ${nmos} ${width}
${prefix}2 n9 vb1 n12 vss ${nmos} ${width}
${prefix}3 n10 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n12 vin1 ib1 vss ${nmos} ${width}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vb2 n11 vdd ${pmos} ${mir}
${prefix}8 n9 vb2 n8 vdd ${pmos} ${mir}
.ends blk_at_0297
