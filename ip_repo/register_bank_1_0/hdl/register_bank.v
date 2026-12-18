
`timescale 1 ns / 1 ps

	module register_bank #
	(
		// Users to add parameters here

		parameter	integer 	FERS_CHeT_NUM = 25,
		parameter	integer		REG_WIDTH	  = 36, // un po' più grosso di quello che serve (34)

		// User parameters ends

		// Parameters of Axi Slave Bus Interface S00_AXI
		parameter	integer 	C_S00_AXI_DATA_WIDTH	= 32,
		parameter 	integer 	C_S00_AXI_ADDR_WIDTH	= 7
	)
	(
		// Users to add ports here
			
		output	[31:0]					control,

		input 	[32*FERS_CHeT_NUM-1:0]	prescaling_CHeT,
		input	[31:0]					prescaling_WDB,
		output	[31:0]					prescaling_Gate,
		output	[31:0]					prescaling_Aperture,
		output	[31:0]					prescaling_Gate_not_Aperture,
		output	[31:0]					prescaling_Exit,
		output	[31:0]					prescaling_Kicker,

		output	[31:0] 					trigger_shaper,
		output	[31:0] 					busy_shaper,

		input 	[32*FERS_CHeT_NUM-1:0]	trigger_counter_CHeT,
		input	[31:0]					trigger_counter_WDB,
		input	[31:0]					trigger_counter_Gate,
		input	[31:0]					trigger_counter_Aperture,
		input	[31:0]					trigger_counter_Gate_not_Aperture,
		input	[31:0]					trigger_counter_Exit,
		input	[31:0]					trigger_counter_Kicker,

		input	[31:0]					total_time,
		input	[31:0] 					live_time,

		// User ports ends


		// Ports of Axi Slave Bus Interface S00_AXI
		input 	wire	s00_axi_aclk,
		input 	wire  	s00_axi_aresetn,
		input 	wire 	[C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
		input 	wire 	[2 : 0] s00_axi_awprot,
		input 	wire  	s00_axi_awvalid,
		output 	wire  	s00_axi_awready,
		input 	wire 	[C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
		input 	wire 	[(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
		input 	wire  	s00_axi_wvalid,
		output 	wire  	s00_axi_wready,
		output 	wire 	[1 : 0] s00_axi_bresp,
		output 	wire  	s00_axi_bvalid,
		input 	wire  	s00_axi_bready,
		input 	wire 	[C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
		input 	wire 	[2 : 0] s00_axi_arprot,
		input 	wire  	s00_axi_arvalid,
		output 	wire  	s00_axi_arready,
		output 	wire 	[C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
		output 	wire 	[1 : 0] s00_axi_rresp,
		output 	wire  	s00_axi_rvalid,
		input 	wire  	s00_axi_rready
	);

	
// Instantiation of Axi Bus Interface S00_AXI
	register_bank_slave_lite_v1_0_S00_AXI # ( 
		.C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
		.C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
	) register_bank_slave_lite_v1_0_S00_AXI_inst (
		.S_AXI_ACLK(s00_axi_aclk),
		.S_AXI_ARESETN(s00_axi_aresetn),
		.S_AXI_AWADDR(s00_axi_awaddr),
		.S_AXI_AWPROT(s00_axi_awprot),
		.S_AXI_AWVALID(s00_axi_awvalid),
		.S_AXI_AWREADY(s00_axi_awready),
		.S_AXI_WDATA(s00_axi_wdata),
		.S_AXI_WSTRB(s00_axi_wstrb),
		.S_AXI_WVALID(s00_axi_wvalid),
		.S_AXI_WREADY(s00_axi_wready),
		.S_AXI_BRESP(s00_axi_bresp),
		.S_AXI_BVALID(s00_axi_bvalid),
		.S_AXI_BREADY(s00_axi_bready),
		.S_AXI_ARADDR(s00_axi_araddr),
		.S_AXI_ARPROT(s00_axi_arprot),
		.S_AXI_ARVALID(s00_axi_arvalid),
		.S_AXI_ARREADY(s00_axi_arready),
		.S_AXI_RDATA(s00_axi_rdata),
		.S_AXI_RRESP(s00_axi_rresp),
		.S_AXI_RVALID(s00_axi_rvalid),
		.S_AXI_RREADY(s00_axi_rready),
		.register_in(register_in),
		.register_out(register_out)
	);

	// Add user logic here

	wire 	[C_S00_AXI_DATA_WIDTH*REG_WIDTH-1:0] 	register_in;
	wire 	[C_S00_AXI_DATA_WIDTH*REG_WIDTH-1:0] 	register_out;


	// register out
	assign 	control 						= 	register_out[31+(32*00):(32*00)];

	assign 	trigger_shaper 					= 	register_out[31+(32*01):(32*01)];
	assign 	busy_shaper 					= 	register_out[31+(32*02):(32*02)];

	assign	prescaling_Gate					= 	register_out[31+(32*03):(32*03)];
	assign	prescaling_Aperture				= 	register_out[31+(32*04):(32*04)];
	assign	prescaling_Gate_not_Aperture 	= 	register_out[31+(32*05):(32*05)];
	assign	prescaling_Kicker				=	register_out[31+(32*06):(32*06)];
	assign	prescaling_Exit					= 	register_out[31+(32*07):(32*07)];
	assign 	prescaling_WDB					=	register_out[31+(32*08):(32*08)];
	assign 	prescaling_CHeT 				= 	register_out[31+(32*(08+FERS_CHeT_NUM)):(32*09)]; // tot: 1+2+6+25=34


	// register in
	assign 	register_in[31+(32*00):(32*00)] 				= 	total_time;
	assign 	register_in[31+(32*01):(32*01)]					= 	live_time;

	assign 	register_in[31+(32*02):(32*02)] 				= 	trigger_counter_Gate;
	assign 	register_in[31+(32*03):(32*03)] 				= 	trigger_counter_Aperture;
	assign 	register_in[31+(32*04):(32*04)] 				= 	trigger_counter_Gate_not_Aperture;
	assign 	register_in[31+(32*05):(32*05)] 				= 	trigger_counter_Kicker;
	assign 	register_in[31+(32*06):(32*06)]					= 	trigger_counter_Exit;
	assign 	register_in[31+(32*07):(32*07)] 				= 	trigger_counter_WDB;
	assign 	register_in[31+(32*(07+FERS_CHeT_NUM)):(32*08)] = 	trigger_counter_CHeT;

	// set to 0 all the other bits
	assign 	register_in[C_S00_AXI_DATA_WIDTH*REG_WIDTH-1:(32*(08+FERS_CHeT_NUM))] = C_S00_AXI_DATA_WIDTH*REG_WIDTH-1056'b0;

	// User logic ends

	endmodule
