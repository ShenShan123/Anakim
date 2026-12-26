* Adapted from Analog Circuits SKY130. analogtobi_0296, core. See docs/blocks.md.
.subckt blk_at_0296 ib1 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb1 n7 vss ${nmos} ${width}
${prefix}2 n11 vb1 n9 vss ${nmos} ${width}
${prefix}3 n7 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n9 vin1 ib1 vss ${nmos} ${width}
${prefix}5 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 n8 vdd ${pmos} ${mir}
${prefix}8 n11 n11 n10 vdd ${pmos} ${mir}
.ends blk_at_0296
