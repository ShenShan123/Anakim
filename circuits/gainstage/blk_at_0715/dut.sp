* Adapted from Analog Circuits SKY130. analogtobi_0715, core. See docs/blocks.md.
.subckt blk_at_0715 ib1 ib2 ib3 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n17 n18 ib3 vdd ${pmos} ${mir}
${prefix}2 n12 vout1 ib3 vdd ${pmos} ${mir}
${prefix}3 n12 vout2 ib2 vdd ${pmos} ${mir}
${prefix}4 n17 n18 ib2 vdd ${pmos} ${mir}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vb3 n14 vdd ${pmos} ${mir}
${prefix}8 vout2 vb3 n13 vdd ${pmos} ${mir}
${prefix}9 n17 n17 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 n14 vss ${nmos} ${width}
${prefix}12 n13 vin1 ib1 vss ${nmos} ${width}
${prefix}13 n14 vin2 ib1 vss ${nmos} ${width}
${prefix}14 vout1 vb2 n15 vss ${nmos} ${width}
${prefix}15 vout2 vb2 n16 vss ${nmos} ${width}
${prefix}16 n15 n17 vss vss ${nmos} ${width}
${prefix}17 n16 n17 vss vss ${nmos} ${width}
${prefix}18 vb1 vb1 n13 vss ${nmos} ${width}
.ends blk_at_0715
