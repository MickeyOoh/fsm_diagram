defmodule FsmDiagramTest do
  use ExUnit.Case
  doctest FsmDiagram

  test "transit states check" do
    Process.register(self(), :testpid)
    name = "StateMachine"
    {:ok, pid} = FsmSample1.start(name)
    assert(rec_check(:init, 5))  # wait init state
    # check registered pid == pid from FsmSample1.start()
    reg_pid = Registry.whereis_name({FsmDiagram.Registry, name})
    assert(reg_pid == pid)
    # check if fsm activated exists in fsm_table lists
    m_pid = Registry.whereis_name({FsmDiagram.Registry, "fsm_manager"})
    send(m_pid, {:get_all, self(), :msg, "get all keys"})
    keys = receive do
      {:reply, _from, keys, _} -> keys 
      after 100 -> []
    end
    assert(name in keys)
    # check if fsm task is killed by sending :exit to fsm
    notify(name, :exit, "exit") 
    Process.sleep(5)    
    assert(Process.alive?(pid) == false)
  end

  test "transit state machine" do
    Process.register(self(), :testpid)
    name = "StateMachine"
    {:ok, pid} = FsmSample1.start(name)
    assert(rec_check(:init, 5))  # wait init state
    # check when reactivate FsmSample1 
    {result, _spid} = FsmSample1.start(name)
    assert(result == :error)
    # :init -> :state1    
    send(pid, {:state1, self(), "state1", 0})
    assert(rec_check(:state1, 5))  # wait init state
    {_kye, func, _argv, _v2} = FsmDiagram.get_fsm(name) 
    # remove module name from func and get func as an atom
    {:name, func_name} = :erlang.fun_info(func, :name)
    assert(func_name == :state1)
    # transit to :state2
    send(pid, {:state2, self(), "state2", 0})
    assert(rec_check(:state2, 5))  # wait init state
    func = FsmDiagram.get_elm(name, :func) 
    {:name, func_name} = :erlang.fun_info(func, :name)
    assert(func_name == :state2)
    notify(name, :exit, "exit") 
    Process.sleep(5)
    assert(Process.alive?(pid) == false)
  end
  
  def notify(name, eve, msg) do
    pid = Registry.whereis_name({FsmDiagram.Registry, name})
    send(pid, {eve, self(), :msg, msg})
  end
  
  defp rec_check(event, timeout) do
    receive do
      {^event, _from, _msg, _msg2} -> true
    after timeout ->
      false
    end
  end
  
end

