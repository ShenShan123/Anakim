* Adapted from Analog Circuits SKY130. analogtobi_0320, core. See docs/blocks.md.
.subckt blk_at_0320 ib1 ib2 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n10 vin2 ib1 vss ${nmos} ${width}
${prefix}2 n11 vin1 ib1 vss ${nmos} ${width}
${prefix}3 n12 vb1 n14 vss ${nmos} ${width}
${prefix}4 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}5 n14 n12 vss vss ${nmos} ${width}
${prefix}6 n13 n12 vss vss ${nmos} ${width}
${prefix}7 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n12 vb2 n11 vdd ${pmos} ${mir}
${prefix}10 vout1 vb2 n10 vdd ${pmos} ${mir}
${prefix}11 n14 vin1 ib2 vdd ${pmos} ${mir}
${prefix}12 n13 vin2 ib2 vdd ${pmos} ${mir}
.ends blk_at_0320
