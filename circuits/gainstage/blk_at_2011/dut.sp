* Adapted from Analog Circuits SKY130. analogtobi_2011, core. See docs/blocks.md.
.subckt blk_at_2011 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n13 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n10 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n10 vss vss ${nmos} ${width}
${prefix}7 n14 n10 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n11 n6 vss vss ${nmos} ${width}
${prefix}12 vb1 n8 n11 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n8 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2011
