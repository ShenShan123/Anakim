* Adapted from Analog Circuits SKY130. analogtobi_0281, core. See docs/blocks.md.
.subckt blk_at_0281 ib1 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n10 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vout2 vb1 n10 vss ${nmos} ${width}
${prefix}3 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}4 n13 vin1 ib1 vss ${nmos} ${width}
${prefix}5 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 vb2 n11 vdd ${pmos} ${mir}
${prefix}8 vout1 vb2 n12 vdd ${pmos} ${mir}
.ends blk_at_0281
