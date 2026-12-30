`uvm_analysis_imp_decl(_write)
`uvm_analysis_imp_decl(_read)

// Reference memory for Icarus compatibility.
bit [DATA_WIDTH-1:0] g_async_fifo_model_mem [0:FIFO_DEPTH-1];

class async_fifo_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(async_fifo_scoreboard)

  uvm_analysis_imp_write #(async_fifo_transaction,
                           async_fifo_scoreboard) write_export;

  uvm_analysis_imp_read #(async_fifo_transaction,
                          async_fifo_scoreboard) read_export;

  int wr_ptr;
  int rd_ptr;
  int fifo_count;

  int pass_count;
  int fail_count;

  int rejected_write_count;
  int rejected_read_count;

  extern function new(string name, uvm_component parent);
  extern virtual function void write_write(async_fifo_transaction t);
  extern virtual function void write_read(async_fifo_transaction t);
  extern virtual function void reset_model();
  extern virtual function void report_phase(uvm_phase phase);

endclass : async_fifo_scoreboard


function async_fifo_scoreboard::new(string name,
                                    uvm_component parent);
  super.new(name, parent);

  write_export = new("write_export", this);
  read_export  = new("read_export", this);

  wr_ptr = 0;
  rd_ptr = 0;
  fifo_count = 0;

  pass_count = 0;
  fail_count = 0;

  rejected_write_count = 0;
  rejected_read_count = 0;
endfunction : new


function void async_fifo_scoreboard::write_write(
    async_fifo_transaction t);

  if (t.wr_accepted) begin

    if (fifo_count >= FIFO_DEPTH) begin
      `uvm_error(this.get_name(),
        "Reference FIFO overflow: accepted write with no available space")
      fail_count++;
    end
    else begin
      g_async_fifo_model_mem[wr_ptr] = t.wr_data;

      wr_ptr = (wr_ptr == FIFO_DEPTH-1) ? 0 : wr_ptr + 1;
      fifo_count++;

      pass_count++;

      `uvm_info(this.get_name(), $sformatf(
        "Accepted write: data=0x%0h occupancy=%0d",
        t.wr_data, fifo_count), UVM_MEDIUM)
    end

  end
  else begin

    if (!t.wr_full || fifo_count != FIFO_DEPTH) begin
      `uvm_error(this.get_name(), $sformatf(
        "Invalid rejected write: wr_full=%0b model_occupancy=%0d",
        t.wr_full, fifo_count))
      fail_count++;
    end
    else begin
      rejected_write_count++;

      `uvm_info(this.get_name(), $sformatf(
        "PASS: Write correctly rejected while FIFO full (occupancy=%0d)",
        fifo_count), UVM_LOW)
    end

  end

endfunction : write_write


function void async_fifo_scoreboard::write_read(
    async_fifo_transaction t);

  if (t.rd_accepted) begin

    if (fifo_count == 0) begin
      `uvm_error(this.get_name(),
        "Reference FIFO underflow: accepted read with no expected data")
      fail_count++;
    end
    else begin

      if (g_async_fifo_model_mem[rd_ptr] === t.rd_data) begin
        `uvm_info(this.get_name(), $sformatf(
          "PASS read: expected=0x%0h actual=0x%0h",
          g_async_fifo_model_mem[rd_ptr], t.rd_data), UVM_MEDIUM)
        pass_count++;
      end
      else begin
        `uvm_error(this.get_name(), $sformatf(
          "READ DATA MISMATCH: expected=0x%0h actual=0x%0h",
          g_async_fifo_model_mem[rd_ptr], t.rd_data))
        fail_count++;
      end

      rd_ptr = (rd_ptr == FIFO_DEPTH-1) ? 0 : rd_ptr + 1;
      fifo_count--;

    end

  end
  else begin

    if (!t.rd_empty || fifo_count != 0) begin
      `uvm_error(this.get_name(), $sformatf(
        "Invalid rejected read: rd_empty=%0b model_occupancy=%0d",
        t.rd_empty, fifo_count))
      fail_count++;
    end
    else begin
      rejected_read_count++;

      `uvm_info(this.get_name(),
        "PASS: Read correctly rejected while FIFO empty",
        UVM_LOW)
    end

  end

endfunction : write_read


function void async_fifo_scoreboard::reset_model();

  wr_ptr = 0;
  rd_ptr = 0;
  fifo_count = 0;

  `uvm_info(this.get_name(),
    "Reference FIFO model reset; pending entries discarded",
    UVM_LOW)

endfunction : reset_model


function void async_fifo_scoreboard::report_phase(uvm_phase phase);

  if (fifo_count != 0) begin
    `uvm_error(this.get_name(), $sformatf(
      "Reference FIFO not empty at end of test: %0d entries remaining",
      fifo_count))
    fail_count++;
  end

  `uvm_info(this.get_name(), $sformatf(
    "ASYNC FIFO SCOREBOARD: %s (%0d checks, %0d failed, %0d remaining)",
    (fail_count == 0 && pass_count > 0) ? "PASS" : "FAIL",
    pass_count + fail_count,
    fail_count,
    fifo_count), UVM_NONE)

  `uvm_info(this.get_name(), $sformatf(
    "Rejected operations: writes=%0d reads=%0d",
    rejected_write_count, rejected_read_count), UVM_NONE)

endfunction : report_phase
