* Adapted from Analog Circuits SKY130. analogtobi_0976, core. See docs/blocks.md.
.subckt blk_at_0976 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}2 n4 n4 vdd vdd ${pmos} ${mir}
${prefix}3 vin1 n5 vss vss ${nmos} ${width}
${prefix}4 n5 n5 vss vss ${nmos} ${width}
${prefix}5 vout1 n4 vin1 vss ${nmos} ${width}
${prefix}6 n4 n4 n5 vss ${nmos} ${width}
.ends blk_at_0976
