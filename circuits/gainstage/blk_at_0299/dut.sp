* Adapted from Analog Circuits SKY130. analogtobi_0299, core. See docs/blocks.md.
.subckt blk_at_0299 ib1 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n12 vb1 n13 vss ${nmos} ${width}
${prefix}2 n11 vb1 n15 vss ${nmos} ${width}
${prefix}3 n13 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n15 vin1 ib1 vss ${nmos} ${width}
${prefix}5 vout2 vb4 vss vss ${nmos} ${width}
${prefix}6 vout1 vb4 vss vss ${nmos} ${width}
${prefix}7 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n12 vb2 n14 vdd ${pmos} ${mir}
${prefix}10 n11 vb2 n16 vdd ${pmos} ${mir}
${prefix}11 vout2 n12 vdd vdd ${pmos} ${mir}
${prefix}12 vout1 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_0299
