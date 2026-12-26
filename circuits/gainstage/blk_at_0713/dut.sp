* Adapted from Analog Circuits SKY130. analogtobi_0713, core. See docs/blocks.md.
.subckt blk_at_0713 ib1 ib2 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n9 vb1 n11 vdd ${pmos} ${mir}
${prefix}2 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}3 n11 ib1 ib1 vdd ${pmos} ${mir}
${prefix}4 n10 ib1 ib1 vdd ${pmos} ${mir}
${prefix}5 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 n10 ib1 vdd vdd ${pmos} ${mir}
${prefix}7 n11 ib1 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n9 vss vss ${nmos} ${width}
${prefix}9 n13 n9 vss vss ${nmos} ${width}
${prefix}10 vout1 vb2 n12 vss ${nmos} ${width}
${prefix}11 n9 vb2 n13 vss ${nmos} ${width}
${prefix}12 n11 vin2 ib2 vss ${nmos} ${width}
${prefix}13 n10 vin1 ib2 vss ${nmos} ${width}
C14 vout1 vss 1p
.ends blk_at_0713
