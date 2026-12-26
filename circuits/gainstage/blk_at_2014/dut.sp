* Adapted from Analog Circuits SKY130. analogtobi_2014, core. See docs/blocks.md.
.subckt blk_at_2014 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n7 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 vb2 vss vss ${nmos} ${width}
${prefix}13 vb2 vb2 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_2014
