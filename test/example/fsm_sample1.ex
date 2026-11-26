defmodule FsmSample1 do
  @moduledoc """
  Sample of FsmDiagram for test
  """
  use FsmDiagram

  def start(fsm_id \\ __MODULE__) do
    fsm_start(fsm_id, :init, [0])
  end

  def init(argv) do
    pid = Process.whereis(:testpid)
    send(pid, {:init, self(), 0, 0})
    _init(argv)
  end
    defp _init(argv) do
      receive do
       {:state1, _from, _msg, _arg}  -> trans_state(__MODULE__, :state1, [0])
       {:exit, _from, _msg, _arg}  -> func = get_elm(:func)
                                      {:error, func} 
        _ -> _init(argv)
      end
    end

  def state1(argv) do
    pid = Process.whereis(:testpid)
    send(pid, {:state1, self(), 0, 0})
    _state1(argv)
  end
    defp _state1(argv) do
      receive do
       {:state2, _from, _msg, _arg}  -> trans_state(__MODULE__, :state2, [0])
       {:exit, _from, _msg, _arg}  -> func = get_elm(:func)
                                      {:error, func} 
        _ -> _state1(argv)
      end
    end

  def state2(argv) do
    pid = Process.whereis(:testpid)
    send(pid, {:state2, self(), 0, 0})
    _state2(argv)
  end
    defp _state2(argv) do
      receive do
       {:state1, _from, _msg, _arg}  -> trans_state(__MODULE__, :state1, [0])
       {:exit, _from, _msg, _arg}  -> func = get_elm(:func)
                                      {:error, func} 
        _ -> _state2(argv)
      end
    end
end
