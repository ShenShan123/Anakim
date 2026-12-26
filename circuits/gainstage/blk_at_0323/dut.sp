* Adapted from Analog Circuits SKY130. analogtobi_0323, core. See docs/blocks.md.
.subckt blk_at_0323 ib1 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n10 vin1 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n10 vss ${nmos} ${width}
${prefix}3 vout2 vb1 n13 vss ${nmos} ${width}
${prefix}4 n13 vin2 ib1 vss ${nmos} ${width}
C5 vout1 vss 1p
C6 vout2 vss 1p
${prefix}7 vout1 vb2 n11 vdd ${pmos} ${mir}
${prefix}8 vout2 vb2 n12 vdd ${pmos} ${mir}
${prefix}9 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n12 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_0323
