* Adapted from Analog Circuits SKY130. analogtobi_0970, core. See docs/blocks.md.
.subckt blk_at_0970 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n6 n12 vdd ${pmos} ${mir}
${prefix}2 n11 n6 n13 vdd ${pmos} ${mir}
${prefix}3 n6 n6 n7 vdd ${pmos} ${mir}
${prefix}4 n12 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 n6 n6 vss vss ${nmos} ${width}
${prefix}8 n8 n6 vss vss ${nmos} ${width}
${prefix}9 n9 vin1 n8 vss ${nmos} ${width}
${prefix}10 n10 vin2 n8 vss ${nmos} ${width}
${prefix}11 vout1 vb1 n10 vss ${nmos} ${width}
${prefix}12 n11 vb1 n9 vss ${nmos} ${width}
.ends blk_at_0970
